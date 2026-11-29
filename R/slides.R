get_report_counts <- function(results, config_gebiedsniveaus, report_id) {
  
  report_gebieden <- config_gebiedsniveaus |>
    dplyr::filter(rapportage_id == report_id) |>
    dplyr::select(gebied_variabele, gebied_waarde) |>
    dplyr::distinct()

  results |>
    dplyr::semi_join(report_gebieden, by = c("gebied_variabele", "gebied_waarde"))
}


get_slide_data <- function(report_results, config_slides, sl_id, ph_id) {
  
  slide_rows <- config_slides |>
    dplyr::filter(slide_id == sl_id, placeholder_id == ph_id) |>
    dplyr::select(variabele, waarde, uitsplitsing_variabele, gebied_variabele = gebiedsniveau_id) |>
    dplyr::distinct()

  report_results |>
    dplyr::inner_join(slide_rows, by = c("variabele", "waarde", "uitsplitsing_variabele", "gebied_variabele"))
}


get_weergave <- function(weergave_df, slide_id, placeholder_id) {
  weergave_df |>
    dplyr::filter(slide_id == slide_id, placeholder_id == placeholder_id)
}




  config <- load_config(CONFIG_PATH)
  required_variables <- get_required_variables(config)
  validate_all_data_files(config, required_variables, DATA_DIR)
  data_list <- load_all_data(config, required_variables, DATA_DIR)
  computation_plan <- create_computation_plan(config)
  counts <- compute_all_counts(data_list, computation_plan)
  results <- compute_all_percentages(counts)

get_report_counts(results, config$gebiedsniveaus, "Zandwijk") |>
  get_slide_data(config$slides, "Variant 1", "Staafgrafiek 2")
