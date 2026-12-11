# Alles wat build_report nodig heeft voor één rapportage. Geen officer, geen bestanden.
prepare_report <- function(config, results, report_id) {

  report_row   <- get_report_config(config, report_id)
  slide_config <- get_slide_config_by_tab(config, report_row$tabblad_id)

  weergave <- config$weergave |>
    dplyr::filter(tabblad_id == report_row$tabblad_id)

  list(
    report_row   = report_row,
    slide_config = slide_config,
    report_data  = get_report_data(results, config$gebiedsniveaus, report_id),
    plan         = build_slide_plan(slide_config, weergave)
  )
}