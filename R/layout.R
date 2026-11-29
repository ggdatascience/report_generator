build_chart_theme <- function(font = GLOBAL_FONT, legendposition = "b") {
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
    legend_position = legendposition
  )
}

apply_chart_style <- function(graph,
                              graphtitle = NULL,
                              chartdirection = "vertical",
                              ticklabelposition = "low",
                              ylimit = 1,
                              datalabels = TRUE,
                              labelposition = "outEnd",
                              labelcolor = "black",
                              font = GLOBAL_FONT) {
  graph |>
    mschart::set_theme(build_chart_theme(font = font)) |>
    mschart::chart_data_stroke("transparent") |>
    mschart::chart_labels(title = graphtitle, xlab = NULL, ylab = NULL) |>
    mschart::chart_ax_x(major_tick_mark = "none", tick_label_pos = ticklabelposition) |>
    mschart::chart_ax_y(limit_min = 0, limit_max = ylimit, num_fmt = "0%", major_tick_mark = "none") |>
    mschart::chart_data_labels(show_val = datalabels, num_fmt = "0%", position = labelposition) |>
    mschart::chart_labels_text(officer::fp_text(font.size = 8, font.family = font, color = labelcolor)) |>
    mschart::chart_settings(dir = chartdirection)
}
