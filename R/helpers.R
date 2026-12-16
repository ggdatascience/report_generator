#' Tonen van een pipeline-stap
#'
#' Toont een stap in de pipeline-voortgang via `cli`-progress.
#'
#' @param message Bericht voor de stap.
#'
#' @return De `cli`-progress, onzichtbaar voor de aanroeper.
#' @keywords internal
progress_step <- function(message) {
  
  cli::cli_progress_step(message)

}

#' Vaststellen van de vereiste variabelen per databestand
#'
#' Verzamelt per `data_id` de kolommen die in slide-configs, gebiedsniveaus en
#' de data-sheet gebruikt worden (`tijd_variabele`, `variabele`,
#' `uitsplitsing_variabele`, `gebied_variabele`, `weegfactor_gebied` en
#' `weegfactor_indicator`). Kolommen die in een tabblad ontbreken worden
#' overgeslagen, zodat de helper ook bruikbaar is vóórdat `assert_valid()` faalt.
#'
#' @param config Ingelezen workbook-configuratie.
#'
#' @return Tibble met kolommen `data_id` en `variables` (list-column met de
#'   unieke variabele-namen).
#' @keywords internal
get_required_variables <- function(config) {

  slide_vars <- purrr::map_dfr(
    get_slide_configs(config),
    ~ {
      kolommen <- intersect(
        c("variabele", "uitsplitsing_variabele", "weegfactor_indicator"),
        names(.x)
      )
      purrr::map_df(kolommen, \(kolom) {
        dplyr::select(.x, data_id, variable = all_of(kolom))
      })
    }
  )
  
  var_kolom <- function(tabblad, kolom) {
    if (is.null(tabblad) || !kolom %in% names(tabblad)) return(NULL)
    dplyr::transmute(tabblad, data_id, variable = .data[[kolom]])
  }

  dplyr::bind_rows(
    var_kolom(config$data, "tijd_variabele"),
    slide_vars,
    var_kolom(config$gebiedsniveaus, "gebied_variabele"),
    var_kolom(config$gebiedsniveaus, "weegfactor_gebied")
  ) |>
    dplyr::filter(!is.na(variable), variable != "") |>
    dplyr::distinct() |>
    dplyr::group_by(data_id) |>
    dplyr::summarise(
      variables = list(unique(variable)),
      .groups = "drop"
    )
}

#' Maken van het databestand-plan
#'
#' Combineert de data-sheet met de vereiste variabelen per `data_id`, zodat
#' validation en laden weten welk bestand met welke kolommen gelezen moet worden.
#'
#' @param config Ingelezen workbook-configuratie.
#' @param required_variables Tibble zoals door `get_required_variables()`.
#'
#' @return Tibble met kolommen `data_id`, `bestandsnaam_data` en `variables`.
#' @keywords internal
get_data_file_plan <- function(config, required_variables) {
 
  config$data |>
    dplyr::inner_join(required_variables, by = "data_id") |>
    dplyr::select(data_id, bestandsnaam_data, variables)

}

#' Filteren van berekende resultaten per rapportage
#'
#' Beperkt de resultatentabel tot de gebieden (gebiedsvariabele en -waarde) die
#' in de gebiedsniveaus van deze rapportage staan.
#'
#' @param results Tibble met alle berekende resultaten.
#' @param config_gebiedsniveaus Tibble met de gebiedsniveau-configuratie.
#' @param report_id De rapportage-ID om te filteren op.
#'
#' @return Tibble met de resultaten voor dit rapportagegebied.
#' @keywords internal
get_report_data <- function(results, config_gebiedsniveaus, report_id) {
  
  report_gebieden <- config_gebiedsniveaus |>
    dplyr::filter(rapportage_id == report_id) |>
    dplyr::select(gebied_variabele, gebied_waarde) |>
    dplyr::distinct()
  
  results |>
    dplyr::semi_join(report_gebieden, by = c("gebied_variabele", "gebied_waarde"))
  
}

#' Ophalen van de rapportage-configuratie
#'
#' Geeft de regel uit het rapportage-tabblad die bij dit rapportage-ID hoort.
#'
#' @param config Ingelezen workbook-configuratie.
#' @param report_id De rapportage-ID.
#'
#' @return Tibble (één regel) met de rapportage-configuratie.
#' @keywords internal
get_report_config <- function(config, report_id) {
  
  config$rapportages |>
    dplyr::filter(rapportage_id == report_id)
  
}

#' Ophalen van alle slide-configs
#'
#' Geeft de (al in `load_config()` uitgevouwen) slide-configs terug, genest per
#' tabblad_id.
#'
#' @param config Ingelezen workbook-configuratie.
#'
#' @return Lijst met namen met de slide-configs per tabblad.
#' @keywords internal
get_slide_configs <- function(config) {

  config$slide_configs

}


#' Ophalen van de slide-configs van één tabblad
#'
#' Geeft de slide-configs van één tabblad terug.
#'
#' @param config Ingelezen workbook-configuratie.
#' @param tabblad_id Het tabblad-ID.
#'
#' @return Tibble met de slide-configs van dat tabblad.
#' @keywords internal
get_slide_config_by_tab <- function(config, tabblad_id) {

  config$slide_configs[[tabblad_id]]

}

#' Koppelen van slide-configs aan berekende resultaten
#'
#' Geeft één rij per (slide_id, placeholder_id, variabele, waarde,
#' uitsplitsing_variabele), gekoppeld aan de berekende resultaten voor die
#' rapportage. Ook niet-getoonde rijen (`show_pct` FALSE) worden teruggegeven;
#' de content generators beslissen hoe onderdrukking zichtbaar wordt (lege plek
#' in de grafiek).
#'
#' @param report_data Tibble met resultaten voor deze rapportage.
#' @param slide_config Tibble met de (uitgevouwen) slide-configs.
#' @param slide_id Het slide-ID.
#' @param placeholder_id De placeholder-ID.
#'
#' @return Tibble met slide-config- en resultaatkolommen.
#' @keywords internal
get_placeholder_data <- function(report_data, slide_config, slide_id, placeholder_id) {

  slide_rows <- slide_config |>
    dplyr::filter(slide_id == .env$slide_id, placeholder_id == .env$placeholder_id) |>
    dplyr::select(variabele, waarde, uitsplitsing_variabele, gebiedsniveau_id) |>
    dplyr::distinct()

  report_data |>
    dplyr::inner_join(slide_rows, by = c("variabele", "waarde", "uitsplitsing_variabele", "gebiedsniveau_id"))
}

#' Maken van het slide-plan met weergave-instellingen
#'
#' Combineert de slide-configs met de weergave-instellingen uit het weergave-
#' tabblad. Placeholder-rijen zonder weergave-rij krijgen de standaardwaarden
#' uit `WEERGAVE_DEFAULTS`. Tekstkolommen worden altijd naar character gecast:
#' readxl leest een volledig lege kolom als logisch.
#'
#' @param slide_config Tibble met de (uitgevouwen) slide-configs.
#' @param weergave_tabblad Tibble met het weergave-tabblad, of leeg.
#'
#' @return Tibble met slide- en placeholder-rijen en de weergave-instellingen.
#' @keywords internal
build_slide_plan <- function(slide_config, weergave_tabblad) {

  weergave <- weergave_tabblad |>
    dplyr::mutate(
      slide_id = as.numeric(slide_id),
      limiet_y_as = as.numeric(limiet_y_as)
    )

  # readxl leest een volledig lege kolom als logisch; tekstkolommen daarom altijd naar character.
  tekstkolommen <- names(WEERGAVE_DEFAULTS)[purrr::map_lgl(WEERGAVE_DEFAULTS, is.character)]
  for (kolom in setdiff(tekstkolommen, names(weergave))) {
    weergave[kolom] <- NA_character_
  }
  voorhanden <- intersect(tekstkolommen, names(weergave))
  if (length(voorhanden) > 0) {
    weergave[voorhanden] <- lapply(weergave[voorhanden], as.character)
  }

  slide_config |>
    dplyr::distinct(slide_id, slide_indeling, placeholder_id, type, omschrijving) |>
    dplyr::mutate(slide_id = as.numeric(slide_id)) |>
    dplyr::left_join(weergave, by = c("slide_id", "placeholder_id")) |>
    tidyr::replace_na(WEERGAVE_DEFAULTS)
}

#' Aanmaken van een map indien nodig
#'
#' Maakt de opgegeven map aan (inclusief tussenliggende mappen) wanneer die
#' nog niet bestaat.
#'
#' @param target Het te controleren/doel-mapspad.
#'
#' @return Invisible; doet niets wanneer de map al bestaat.
#' @keywords internal
create_dir <- function(target) {
  
  if(!dir.exists(target)) {

    dir.create(target, recursive = TRUE)

  } 

}