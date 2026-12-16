progress_step <- function(message) {
  
  cli::cli_progress_step(message)

}

get_required_variables <- function(config) {

  # Kolommen die in de slide-configs aanwezig zijn; één slide-tabblad mag een kolom
  # missen (dat meldt validate_slide_configs()), dus per tabblad afzonderlijk filteren
  # houdt deze helper bruikbaar in losse aanroepen (bijv. test/error_cases.R).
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
  
  # Variabele-kolommen per tabblad; ontbrekende kolommen worden overgeslagen,
  # zodat deze helper ook bruikbaar is vóórdat assert_valid() faalt (bijv.
  # test/error_cases.R, dat de fasen los aanroept).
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

get_data_file_plan <- function(config, required_variables) {
 
  config$data |>
    dplyr::inner_join(required_variables, by = "data_id") |>
    dplyr::select(data_id, bestandsnaam_data, variables)

}

get_report_data <- function(results, config_gebiedsniveaus, report_id) {
  
  report_gebieden <- config_gebiedsniveaus |>
    dplyr::filter(rapportage_id == report_id) |>
    dplyr::select(gebied_variabele, gebied_waarde) |>
    dplyr::distinct()
  
  results |>
    dplyr::semi_join(report_gebieden, by = c("gebied_variabele", "gebied_waarde"))
  
}

get_report_config <- function(config, report_id) {
  
  config$rapportages |>
    dplyr::filter(rapportage_id == report_id)
  
}

# Alle slide-config-tabbladen, genest per tabblad_id.
get_slide_configs <- function(config) {

  config$slide_configs

}


get_slide_config_by_tab <- function(config, tabblad_id) {

  config$slide_configs[[tabblad_id]]

}

# One row per (slide_id, placeholder_id, variabele, waarde, uitsplitsing_variabele),
# gekoppeld aan de berekende resultaten voor die rapportage. Ook rijen die niet getoond
# mogen worden (show_pct FALSE, o.b.v. MIN_CELL_N / MIN_SUBGROUP_N) worden teruggegeven;
# de content generators beslissen hoe onderdrukking zichtbaar wordt (lege plek in de grafiek).
get_placeholder_data <- function(report_data, slide_config, slide_id, placeholder_id) {

  slide_rows <- slide_config |>
    dplyr::filter(slide_id == .env$slide_id, placeholder_id == .env$placeholder_id) |>
    dplyr::select(variabele, waarde, uitsplitsing_variabele, gebiedsniveau_id) |>
    dplyr::distinct()

  report_data |>
    dplyr::inner_join(slide_rows, by = c("variabele", "waarde", "uitsplitsing_variabele", "gebiedsniveau_id"))
}

# Placeholder-rijen gekoppeld aan weergave-instellingen, met standaardwaarden voor ontbrekende rijen.
build_slide_plan <- function(slide_config, weergave_tabblad) {

  weergave <- weergave_tabblad |>
    dplyr::mutate(
      slide_id = as.numeric(slide_id),
      limiet_y_as = as.numeric(limiet_y_as)
    )

  # Textkolommen met een character-standaardwaarde (alles behalve limiet_y_as):
  # readxl leest een volledig lege kolom als logisch, en replace_na kan dan geen
  # character kwetsen. Daarom deze kolommen altijd naar character casten.
  # Ontbrekende kolommen (oudere config-workbooks) eerst als NA_character_ toevoegen,
  # zodat replace_na de standaardwaarden ook daar kan invullen.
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

create_dir <- function(target) {
  
  if(!dir.exists(target)) {

    dir.create(target, recursive = TRUE)

  } 

}