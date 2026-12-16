# Voert de volledige rapportage-pipeline uit: valideer packages en configuratie,
# laad data, bereken resultaten, genereer content, render rapportages en schrijf de samenvatting.
run_report_pipeline <- function(
  config_path, 
  data_dir = DATA_DIR, 
  output_dir = OUTPUT_DIR, 
  save_results = TRUE) {
  
  pipeline_start <- Sys.time()

  progress_step("Beschikbare packages controleren")
  check_required_packages()
  
  progress_step("Configuratie laden")
  config <- load_config(config_path)

  progress_step("Configuratie valideren")
  config_errors <- validate_config(config)
  slide_configs <- get_slide_configs(config)
  slide_config_errors <- validate_slide_configs(slide_configs)

  combined_config_errors <- dplyr::bind_rows(
    config_errors, slide_config_errors, config$slide_config_errors,
    validate_weergave(config$weergave)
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
  report_results <- build_all_reports(config, results, output_dir)

  if (save_results) {

    progress_step("Resultatentabel opslaan")
    writexl::write_xlsx(results, path = file.path(output_dir, "Resultatentabel.xlsx"))

  }

  # Samenvatting ----------------------------------------------------------

  n_gezamd <- sum(purrr::map_lgl(report_results, "gelukt"))
  n_mislukt <- length(report_results) - n_gezamd

  duur <- round(as.numeric(difftime(Sys.time(), pipeline_start, units = "secs")), 1)

  cli::cli_rule("Samenvatting")
  cli::cli_alert_success(
    "{n_gezamd} van {length(report_results)} rapportages opgeslagen in {output_dir}"
  )

  if (n_mislukt > 0) {
    cli::cli_alert_danger("{n_mislukt} rapportages mislukt:")
    purrr::walk(report_results, \(r) {
      if (!r$gelukt) {
        cli::cli_bullets(c(
          "!" = "Rapportage {r$rapportage_id}: {r$fout}"
        ))
      }
    })
  }

  cli::cli_alert_info("Totale doorlooptijd: {duur}s")

}
