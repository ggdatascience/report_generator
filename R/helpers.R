progress_step <- function(message) {
  
  cli::cli_progress_step(message)

}

get_required_variables <- function(config) {
  
  slide_configs <- get_slide_configs(config)
  
  slide_vars <- purrr::map_dfr(
    slide_configs,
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

get_report_config <- function(config, id) {
  
  config$rapportages |>
    dplyr::filter(rapportage_id == id)
  
}

get_slide_configs <- function(config) {
  
  config[config$rapportages$tabblad_id]
  
}


get_slide_config <- function(config, report_config) {
  
  config[[report_config$tabblad_id]]
  
}

get_content_data <- function(report_data, config_slides, sl_id, ph_id) {
  
  slide_rows <- config_slides |>
    dplyr::filter(slide_id == sl_id, placeholder_id == ph_id) |>
    dplyr::select(variabele, waarde, uitsplitsing_variabele, gebied_variabele = gebiedsniveau_id) |>
    dplyr::distinct()
  
  report_data |>
    dplyr::inner_join(slide_rows, by = c("variabele", "waarde", "uitsplitsing_variabele", "gebied_variabele"))
}

get_slide_names <- function(config_slides) {
  
  config_slides$slide_indeling[unique(config_slides$slide_id)]
  
}


get_weergave <- function(weergave_df, slide_id, placeholder_id) {
  
  weergave_df |>
    dplyr::filter(slide_id == slide_id, placeholder_id == placeholder_id)
  
}


create_dir <- function(target) {
  
  if(!dir.exists(target)) {

    dir.create(target, recursive = TRUE)

  } 

}