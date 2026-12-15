# Voert de volledige rapportage-pipeline uit: valideer packages en configuratie,
# laad data, bereken resultaten, genereer content, render rapportages en schrijf het logboek.
run_report_pipeline <- function(
  config_path = CONFIG_PATH, 
  data_dir = DATA_DIR, 
  output_dir = OUTPUT_DIR, 
  save_results = TRUE) {
  
  progress_step("Beschikbare packages controleren")
  check_required_packages()
  
  progress_step("Configuratie laden")
  config <- load_config(config_path)

  progress_step("Configuratie valideren")
  config_errors <- validate_config(config)
  slide_configs <- get_slide_configs(config)
  slide_config_errors <- validate_slide_configs(slide_configs)

  combined_config_errors <- dplyr::bind_rows(
    config_errors, slide_config_errors, config$slide_config_errors
  )

  assert_valid(combined_config_errors, "Configuratie")

  required_variables <- get_required_variables(config)

  progress_step("Databestanden valideren")
  data_errors <- validate_data_files(config, required_variables, data_dir)

  assert_valid(data_errors, "Databestanden")

  progress_step("Databestanden laden")
  data_list <- load_all_data(config, required_variables, data_dir)

  progress_step("Stappenplan voor berekeningen maken")
  computation_plan <- create_computation_plan(config$data, config$gebiedsniveaus, slide_configs)

  progress_step("Aantallen berekenen")
  counts <- compute_all_counts(data_list, computation_plan, config$labels)

  progress_step("Percentages berekenen")
  results <- compute_all_percentages(counts)

  progress_step("Rapportages maken en opslaan")
  build_all_reports(config, results, output_dir)

  if (save_results) {

    progress_step("Resultatentabel opslaan")
    writexl::write_xlsx(results, path = file.path(output_dir, "Resultatentabel.xlsx"))
    
  }

  # progress_step("Logboek schrijven")
  # write_report_log()

}
