#' Voorbereiden van één rapportage
#'
#' Bundelt alles wat `build_report()` nodig heeft voor één rapportage: de
#' rapportageregel, de slide-configs van het tabblad, de resultaten voor dit
#' rapportagegebied en het slide-plan. Geen officer of bestanden in deze fase.
#'
#' @param config Ingelezen workbook-configuratie.
#' @param results Tibble met alle berekende resultaten.
#' @param report_id De rapportage-ID.
#'
#' @return Lijst met `report_row`, `slide_config`, `report_data` en `plan`.
#' @keywords internal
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