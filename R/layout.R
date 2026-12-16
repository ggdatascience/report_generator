#' Bouwen van het mschart-thema
#'
#' Maakt een mschart-thema met de projectlettertipes en -formaten: titel
#' vetgedrukt, as- en assenbetekenislabels in de projectfont, geen rasterlijnen
#' en zichtbare as-ticks.
#'
#' @param font Lettertype voor de grafiek. Standaard `GLOBAL_FONT`.
#' @param legend_position Positie van de legenda (`l`, `t`, `r`, `b` of `""`).
#'
#' @return Een `mschart`-thema-object.
#' @keywords internal
build_chart_theme <- function(font = GLOBAL_FONT, legend_position) {
  mschart::mschart_theme(
    main_title      = officer::fp_text(font.size = 9, bold = TRUE, font.family = font, color = "black"),
    axis_title_x    = officer::fp_text(font.size = 9, font.family = font),
    axis_title_y    = officer::fp_text(font.size = 9, font.family = font),
    axis_text_x     = officer::fp_text(font.size = 8, font.family = font),
    axis_text_y     = officer::fp_text(font.size = 9, font.family = font),
    legend_text     = officer::fp_text(font.size = 8, font.family = font),
    grid_major_line = officer::fp_border(style = "none"),
    axis_ticks_x    = officer::fp_border(width = 1),
    axis_ticks_y    = officer::fp_border(width = 1),
    legend_position = legend_position
  )
}

#' Toepassen van de grafiek-stijl
#'
#' Past de gestandaardiseerde opmaak toe op een mschart-grafiek: transparante
#' omtrek, assen zonder raster/ticks-markeringen, percentage-formaat op de
#' y-as en datapercantages, het projectthema en de grafiekrichting.
#'
#' @param graph Het mschart-object om op in te stylen.
#' @param graph_title Titel voor de grafiek; `NULL` laat de titel weg.
#' @param chart_direction `verticaal` of `horizontaal` (Nederlandse configwaarde).
#' @param tick_label_position Positie van de tick labels (`low`, `high`, `nextTo`).
#' @param y_limit Bovengrens van de y-as.
#' @param data_labels Of de datapercantages bij de staven getoond worden.
#' @param label_position Positie van de datapercantages (`outEnd`, `inEnd`, ...).
#' @param label_color Kleur van de datapercantages.
#' @param font Lettertype voor de grafiek. Standaard `GLOBAL_FONT`.
#' @param legend_position Positie van de legenda.
#'
#' @return Het gestylede mschart-object.
#' @keywords internal
apply_chart_style <- function(graph,
                              graph_title = NULL,
                              chart_direction = "vertical",
                              tick_label_position = "low",
                              y_limit = 1,
                              data_labels = TRUE,
                              label_position = "outEnd",
                              label_color = "black",
                              font = GLOBAL_FONT,
                              legend_position) {
  # Config gebruikt Nederlandse waarden ("verticaal"/"horizontaal");
  # OOXML kent alleen "vertical"/"horizontal".
  dir <- if (chart_direction == "horizontaal") "horizontal" else "vertical"

  graph |>
    mschart::chart_data_stroke("transparent") |>
    mschart::chart_labels(title = graph_title, xlab = NULL, ylab = NULL) |>
    mschart::chart_ax_x(major_tick_mark = "none", tick_label_pos = tick_label_position) |>
    mschart::chart_ax_y(limit_min = 0, limit_max = y_limit, num_fmt = "0%", major_tick_mark = "none") |>
    mschart::chart_data_labels(show_val = data_labels, num_fmt = "0%", position = label_position) |>
    mschart::chart_labels_text(officer::fp_text(font.size = 8, font.family = font, color = label_color)) |>
    mschart::set_theme(build_chart_theme(font = font, legend_position = legend_position)) |>
    mschart::chart_settings(dir = dir)
}
