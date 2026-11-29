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


build_ms_barchart <- function(data) {
  
  has_uitsplitsing <- all(!is.na(data$uitsplitsing_variabele))
  
  groups <- if (has_uitsplitsing) unique(data$uitsplitsing_waarde_label) else unique(data$gebied_waarde_label)

  mschart::ms_barchart(
    data,
    x = "waarde_label",
    y = "pct",
    group = if (has_uitsplitsing) "uitsplitsing_waarde_label" else "gebied_waarde_label"
  ) |>
  mschart::chart_data_fill(
    values = setNames(COLOR_PALETTE[seq_along(groups)], groups)
  ) |>
  apply_chart_style(
    graphtitle        = "Test",
    ticklabelposition = "low",
    ylimit            = 1,
    datalabels        = TRUE,
    labelposition     = "outEnd",
    chartdirection    = "vertical"
  )
}


get_report_counts(results, config$gebiedsniveaus, "Zandwijk") |>
  get_slide_data(config$slides, "Variant 1", "Staafgrafiek 6") |>
  build_ms_barchart() |>
  print(preview = TRUE)
