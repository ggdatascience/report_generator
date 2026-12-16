get_current_date <- function(format = 2, ...) {
  
  if (format == 1)
    
    Sys.Date() |>
    format(format = "%d-%m-%Y")
  
  else if (format == 2)
    
    Sys.Date() |>
    format("%e %B %Y") |>
    trimws()
  
}

build_ms_barchart <- function(
  data, 
  title,
  y_limit = 1,
  data_labels = TRUE,
  label_position = "outEnd",
  chart_direction = "vertical",
  legend_position) {
  
  # Tick labels alleen tonen bij meer dan één label op de x-as; bij één label verbergen.
  # Geteld op waarde_label (de eigenlijke x-as), want variabele telt meerdere
  # rapportagegebieden per variabele als aparte waarden.
  # tick_label <- if (dplyr::n_distinct(data$waarde_label) > 1) "nextTo" else "none"
  tick_label <- "nextTo"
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
      graph_title        = title,
      tick_label_position = tick_label,
      y_limit            = y_limit,
      data_labels        = data_labels,
      label_position     = label_position,
      chart_direction    = chart_direction,
      legend_position    = legend_position
    )
}