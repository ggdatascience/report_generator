progress_step <- function(message) {
  
  cli::cli_progress_step(message)

}

get_required_variables <- function(config) {

  slide_vars <- purrr::map_dfr(
    get_slide_configs(config),
    ~ dplyr::bind_rows(
      dplyr::select(.x, data_id, variable = variabele),
      dplyr::select(.x, data_id, variable = uitsplitsing_variabele),
      dplyr::select(.x, data_id, variable = weegfactor_indicator)
    )
  )
  
  dplyr::bind_rows(
    dplyr::select(config$data,
                  data_id,
                  variable = tijd_variabele
    ),
    
    slide_vars,
    
    dplyr::select(config$gebiedsniveaus,
                  data_id,
                  variable = gebied_variabele
    ),
    
    dplyr::select(config$gebiedsniveaus,
                  data_id,
                  variable = weegfactor_gebied
    )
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
# gekoppeld aan de berekende resultaten voor die rapportage.
get_placeholder_data <- function(report_data, slide_config, slide_id, placeholder_id) {

  slide_rows <- slide_config |>
    dplyr::filter(slide_id == .env$slide_id, placeholder_id == .env$placeholder_id) |>
    dplyr::select(variabele, waarde, uitsplitsing_variabele, gebiedsniveau_id) |>
    dplyr::distinct()

  report_data |>
    dplyr::inner_join(slide_rows, by = c("variabele", "waarde", "uitsplitsing_variabele", "gebiedsniveau_id"))
}

# Toont alle data die voor een placeholder in de gegenereerde content wordt gebruikt.
# Meeneem barend: weergave-instellingen (type, limiet_y_as, ...) voor dezelfde placeholder.
get_content_data <- function(config, results, report_id, slide_id, placeholder_id) {

  report_row <- get_report_config(config, report_id)
  slide_config <- get_slide_config_by_tab(config, report_row$tabblad_id)
  report_data <- get_report_data(results, config$gebiedsniveaus, report_id)

  data <- get_placeholder_data(report_data, slide_config, slide_id, placeholder_id)

  list(data = data, weergave = get_placeholder_weergave(config, report_row, slide_id, placeholder_id))
}

get_placeholder_weergave <- function(config, report_row, slide_id, placeholder_id) {

  config$weergave |>
    dplyr::filter(tabblad_id == report_row$tabblad_id, slide_id == slide_id, placeholder_id == placeholder_id)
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