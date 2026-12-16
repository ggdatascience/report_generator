#' Valideren van de config-tabbladen
#'
#' Controleert of de vereiste tabbladen aanwezig zijn en of elke tabblad de
#' vereiste kolommen bevat. Elke vastgestelde vaststelling wordt als regel in
#' een foutentabel geretourneerd.
#'
#' @param config Lijst met namen met ingelezen tabbladen, zoals door `load_config()`.
#' @param required_tables Lijst met per tabblad de vereiste kolommen. Standaard
#'   `REQUIRED_TABLES`.
#'
#' @return Tibble met kolommen `tabblad`, `probleem` en (ind van toepassing)
#'   `ontbrekende_kolom`; leeg wanneer de config in orde is.
#' @keywords internal
validate_config <- function(config, required_tables = REQUIRED_TABLES) {
  
  purrr::map_dfr(names(required_tables), \(tabblad) {
    if (is.null(config[[tabblad]])) {
      tibble::tibble(
        tabblad = tabblad, 
        probleem = "sheet ontbreekt")
    } else {
      missing <- find_missing_elements(required_tables[[tabblad]], names(config[[tabblad]]))
    if (!is.null(missing)) {
        tibble::tibble(
          tabblad = tabblad, 
          probleem = "kolom ontbreekt", 
          ontbrekende_kolom = missing)
    }
}
  })

}

#' Inlezen en opbouwen van de workbook-configuratie
#'
#' Leest het config-bestand in, breidt de slide-configs uit tot één rij per
#' variabele-combinatie (`unnest_slide_configs`) en verzamelt split-lengte-
#' afwijkingen per tabblad in `slide_config_errors`.
#'
#' @param path Bestandspad naar het config-bestand (.xlsx).
#'
#' @return Lijst met namen met de tabbladen, waarbij `slide_configs` een lijst met
#'   namen is van de uitgevouwen slide-configs per tabblad en `slide_config_errors`
#'   een foutentabel bevat (leeg wanneer alles in orde is).
#' @keywords internal
load_config <- function(path) {

  check_file_exists(path)

  sheetnames <- readxl::excel_sheets(path)

  config <- read_xlsx_sheets(path, sheetnames)

  result <- unnest_slide_configs(config)
  config$slide_configs <- result$slide_configs
  # Split-lengte-fouten per slide-tabblad, met de naam van dat tabblad als `tabblad`.
  config$slide_config_errors <- purrr::imap_dfr(
    result$per_tabblad,
    \(slides, tabblad_id) check_split_lengths(slides, tabblad = tabblad_id)
  )

  config

}

# Naam van het tabblad met basis-configuratietabbladen (rapportages, data, ...).
CONFIG_TABBLAD <- "rapportages"

# Kolommen in de slide-configs waar meerdere waarden op een rij kunnen staan,
# gescheiden door een puntkomma. Alleen tekstkolommen kunnen hierop gesplitst
# worden; numerieke kolommen gaan per regel mee het meervoud uit.
MULTI_VALUE_COLUMNS <- c("variabele", "waarde", "data_id", "gebiedsniveau_id", "tijd_waarde")

# Alle kolommen die bij het uitvouwen worden meegenomen.
UNNEST_COLUMNS <- MULTI_VALUE_COLUMNS

#' Uitvouwen van de slide-configs per tabblad
#'
#' Neemt elke slide-config (het tabblad dat in `rapportages$tabblad_id` staat)
#' om naar één rij per variabele-combinatie via `unnest_slide_config()`, en
#' geeft de uitgevouwen configs plus de per-tabblad-uitkomsten terug. Controleert
#' ook of de genoemde tabbladen bestaan in het workbook.
#'
#' @param config Lijst met namen met ingelezen tabbladen.
#'
#' @return Lijst met `slide_configs` (lijst met namen, één entry per tabblad) en
#'   `per_tabblad` (de ruwe, niet-uitgevouwen slide-tabbladen).
#' @keywords internal
unnest_slide_configs <- function(config) {

  tabbladen <- unique(config[[CONFIG_TABBLAD]]$tabblad_id)
  tabbladen <- purrr::keep(tabbladen, ~ !is.na(.x) && .x != "")

  if (!all(tabbladen %in% names(config))) {
    rlang::abort(paste(
      "Tabblad_id uit rapportages komt niet voor in het workbook:",
      paste(setdiff(tabbladen, names(config)), collapse = ", ")
    ))
  }

  results <- purrr::set_names(purrr::map(config[tabbladen], unnest_slide_config), tabbladen)

  list(
    slide_configs = results,
    per_tabblad = config[tabbladen]
  )

}

#' Uitvouwen van één slide-config-tabblad
#'
#' Splitst de celwaarden in de multi-value kolommen op ";" tot één rij per
#' variabele-combinatie, herhaalt niet-splitsbare kolommen (bijv. numerieke
#' `tijd_waarde`) per bronrij, en houdt slides zonder waarden (titel- en
#' inhoudsopgaven) als één rij met NA's in de geneste kolommen. Slides blijven
#' in de oorspronkelijke volgorde.
#'
#' @param slides Tibble met de slide-configs van één tabblad.
#'
#' @return Tibble met één rij per variabele-combinatie; `waarde` en
#'   `tijd_waarde` als numeriek.
#' @keywords internal
unnest_slide_config <- function(slides) {
  
  slides <- slides |>
    dplyr::mutate(.rij_id = dplyr::row_number())

  unnest_kolommen <- intersect(UNNEST_COLUMNS, names(slides))

  # Tekstkolommen splitsen op ";". Overige kolommen (bijv. numerieke tijd_waarde)
  # worden per bronrij herhaald, omdat ze niet gesplitst kunnen worden.
  split_cols <- unnest_kolommen[purrr::map_lgl(slides[unnest_kolommen], is.character)]
  pass_cols <- setdiff(unnest_kolommen, split_cols)

  # Slides zonder waarden (zoals titel- en inhoudsopgaven) blijven één rij met NA's.
  cel_met_waarde <- function(x) !is.na(x) && trimws(x) != ""

  heeft_waarden <- if (length(split_cols) > 0) {
    velden <- lapply(slides[split_cols], as.character)
    purrr::pmap_lgl(velden, function(...) any(purrr::map_lgl(list(...), cel_met_waarde)))
  } else {
    rep(TRUE, nrow(slides))
  }

  meervoud <- if (length(split_cols) > 0) {
    purrr::pmap_int(slides[split_cols], split_count_row)
  } else {
    rep(1L, nrow(slides))
  }

  # Rijen met waarden splitsen; kolommen die niet gesplitst worden worden herhaald.
  bron <- slides[heeft_waarden, ]
  meervoud <- meervoud[heeft_waarden]

  gesplitst <- if (length(split_cols) > 0) {
    bron |>
      dplyr::mutate(dplyr::across(dplyr::all_of(split_cols), ~ strsplit(.x, ";", fixed = TRUE))) |>
      tidyr::unnest(dplyr::all_of(split_cols)) |>
      dplyr::mutate(dplyr::across(dplyr::all_of(split_cols), trimws))
  } else {
    bron
  }

  for (col in pass_cols) {
    gesplitst[[col]] <- rep(bron[[col]], times = meervoud)
  }

  # Cellen die leeg zijn (NA of "") worden NA.
  if (length(split_cols) > 0) {
    leeg <- split_cols[purrr::map_lgl(split_cols, \(col) any(is.na(gesplitst[[col]])))]
    if (length(leeg) > 0) {
      gesplitst <- gesplitst |>
        dplyr::mutate(dplyr::across(dplyr::all_of(leeg), ~ tidyr::replace_na(.x, NA_character_)))
    }
  }

  # Rijen zonder waarden weer toevoegen, als één rij met NA's in de geneste kolommen.
  zonder <- slides[!heeft_waarden, , drop = FALSE]
  if (nrow(zonder) > 0) {
    zonder[intersect(UNNEST_COLUMNS, names(zonder))] <-
      lapply(intersect(UNNEST_COLUMNS, names(zonder)), \(col) NA)
    gesplitst <- dplyr::bind_rows(gesplitst, zonder[, names(gesplitst)])
  }

  slides_out <- gesplitst |>
    dplyr::arrange(.rij_id) |>
    dplyr::select(-.rij_id) |>
    dplyr::mutate(
      waarde = as.numeric(waarde),
      tijd_waarde = as.numeric(tijd_waarde)
    )
  slides_out

}

#' Tellen van te splitsen elementen per bronrij
#'
#' Bepaalt over hoeveel kolommen (de splitkolommen) één bronrij uit elkaar moet
#' worden gehaald: het maximum aantal ";"-gesplitste elementen over de
#' teksten. Zonder tekstwaarden telt de rij als één element.
#'
#' @param ... Waarden van de splitkolommen voor één bronrij.
#'
#' @return Integer met het aantal elementen na splitzen.
#' @keywords internal
split_count_row <- function(...) {

  waarden <- list(...)
  texts <- purrr::keep(waarden, ~ is.character(.x) && !is.na(.x) && trimws(.x) != "")

  if (length(texts) == 0) return(1L)

  purrr::map_int(texts, split_count) |> max()

}

#' Controleren van split-lengtes in slide-configs
#'
#' Vergelijkt per bronrij het aantal ";"-gesplitste elementen in `variabele`
#' en `waarde`. Toegestaan: evenveel variabelen als waarden (paarsgewijs), of
#' één variabele met meerdere waarden (betekent "alle categorieën van deze
#' variabele"). Meerdere variabelen met één waarde is een fout, omdat dat
#' meestal een vergeten waarde aangeeft.
#'
#' @param slides Tibble met slide-configs van één tabblad.
#' @param tabblad Optionele tabbladnaam voor de foutentabel.
#'
#' @return Tibble in validate-config-formaat met afwijkingen, of een lege
#'   tibble wanneer alles in orde is.
#' @keywords internal
check_split_lengths <- function(slides, tabblad = NA_character_) {

  # alleen tekstkolommen zijn splitsbaar; een numerieke waarde telt als één element.
  tekst <- purrr::map_lgl(slides[c("variabele", "waarde")], is.character)

  lengths <- slides |>
    dplyr::mutate(
      n_variabele = if (tekst[["variabele"]]) purrr::map_int(variabele, split_count) else rep(1L, dplyr::n()),
      n_waarde = if (tekst[["waarde"]]) purrr::map_int(waarde, split_count) else rep(1L, dplyr::n())
    ) |>
    dplyr::filter(!(n_variabele == n_waarde | n_variabele == 1L))

  if (nrow(lengths) == 0) {
    return(tibble::tibble(
      slide_id = integer(),
      placeholder_id = character(),
      probleem = character(),
      details = character()
    ))
  }

  lengths |>
    dplyr::transmute(
      tabblad = tabblad,
      slide_id,
      placeholder_id,
      probleem = "aantal variabelen en waarden is niet gelijk",
      details = paste0(n_variabele, " variabelen vs ", n_waarde, " waarden")
    )

}

#' Tellen van ";"-gesplitste elementen in één celwaarde
#'
#' Bepaalt het aantal elementen in een celwaarde na splitsen op ";".
#' `NA` of een lege waarde telt als één element.
#'
#' @param x Character-scalar met de celwaarde.
#'
#' @return Integer met het aantal elementen.
#' @keywords internal
split_count <- function(x) {

  if (is.na(x) || trimws(x) == "") return(1L)

  length(strsplit(x, ";", fixed = TRUE)[[1]])

}

#' Valideren van de slide-configs
#'
#' Controleert per tabblad: of de vereiste kolommen aanwezig zijn, of
#' berekeningsrijen (met variabele) een `tijd_waarde` hebben (anders wordt er
#' niet op jaar gefilterd), en of de enum-kolommen (`ENUM_SLIDE_CONFIG`)
#' geldige waarden bevatten.
#'
#' @param slide_configs Lijst met namen met uitgevouwen slide-configs per tabblad.
#' @param required_columns Vereiste kolommen per slide-config-tabblad. Standaard
#'   `REQUIRED_SLIDE_CONFIG_COLUMNS`.
#'
#' @return Tibble in validate-config-formaat met alle vastgestelde problemen;
#'   leeg wanneer alles in orde is.
#' @keywords internal
validate_slide_configs <- function(slide_configs, required_columns = REQUIRED_SLIDE_CONFIG_COLUMNS) {

  problems <- purrr::map_dfr(names(slide_configs), \(tabblad_id) {
    missing <- find_missing_elements(required_columns, names(slide_configs[[tabblad_id]]))
    if (is.null(missing)) {
      return(NULL)
    }
    tibble::tibble(
      tabblad = tabblad_id,
      probleem = "kolom ontbreekt",
      ontbrekende_kolom = missing
    )
  })

  # Berekeningsrijen (met variabele) moeten een tijd_waarde hebben, anders
  # wordt er niet op jaar gefilterd bij het berekenen van cijfers.
  missing_tijd <- purrr::imap_dfr(slide_configs, \(slides, tabblad_id) {
    if (!"tijd_waarde" %in% names(slides)) {
      return(NULL)
    }
    slides |>
      dplyr::filter(!is.na(variabele), variabele != "", is.na(tijd_waarde)) |>
      dplyr::transmute(
        tabblad = tabblad_id,
        slide_id,
        placeholder_id,
        variabele,
        probleem = "tijd_waarde ontbreekt"
      )
  })

  if (nrow(missing_tijd) > 0) {
    problems <- dplyr::bind_rows(problems, missing_tijd)
  }

  # Enum-controles op de slide-configs: geldige type- en weging_type-waarden.
  enum_fouten <- purrr::imap_dfr(slide_configs, \(slides, tabblad_id) {
    purrr::imap_dfr(ENUM_SLIDE_CONFIG, \(geldig, kolom) {
      check_enum(slides, kolom, geldig, tabblad = tabblad_id, context = "slide-config")
    })
  })

  if (nrow(enum_fouten) > 0) {
    problems <- dplyr::bind_rows(problems, enum_fouten)
  }

  problems

}

#' Valideren van het weergave-tabblad
#'
#' Controleert de enum-kolommen van het weergave-tabblad (`ENUM_WEERGAVE`):
#' `grafiek_richting`, `legenda_positie` en `grafiek_sortering`.
#'
#' @param weergave Tibble met het weergave-tabblad, of `NULL`/leeg.
#'
#' @return Tibble in validate-config-formaat met enum-afwijkingen; een lege
#'   tibble wanneer het tabblad leeg is of alles in orde is.
#' @keywords internal
validate_weergave <- function(weergave) {

  if (is.null(weergave) || nrow(weergave) == 0) {
    return(tibble::tibble())
  }

  purrr::imap_dfr(ENUM_WEERGAVE, \(geldig, kolom) {
    check_enum(weergave, kolom, geldig, tabblad = "weergave", context = "weergave")
  })

}

