#' Opvragen van de huidige datum
#'
#' Geeft de huidige datum terug in een gekozen opmaak.
#'
#' @param format Opmaakkeuze: `1` voor `dd-mm-jjjj`, `2` (standaard) voor
#'   "16 december 2026".
#' @param ... Extra argumenten, momenteel niet gebruikt.
#'
#' @return Character-scalar met de datum.
#' @keywords internal
get_current_date <- function(format = 2, ...) {
  
  if (format == 1)
    
    Sys.Date() |>
    format(format = "%d-%m-%Y")
  
  else if (format == 2)
    
    Sys.Date() |>
    format("%e %B %Y") |>
    trimws()
  
}

#' Bouwen van een mschart-staafdiagram
#'
#' Zet berekende percentage-resultaten om in een mschart-staafdiagram met
#' configureerbare opmaak. Onderdrukte cellen (`show_pct` FALSE) krijgen `pct`
#' `NA` en verschijnen daardoor als lege plek, terwijl de categorie zichtbaar
#' blijft op de x-as. De x-as-volgorde wordt vastgelegd via factor levels:
#' mschart sorteert character kolommen anders alfabetisch. Bij een horizontale
#' grafiek wordt de volgorde omgekeerd, omdat PowerPoint de eerste categorie
#' onderaan rendert.
#'
#' @param data Tibble met berekende resultaten (`pct`, `waarde_label` en
#'   groepskolom `gebied_waarde_label` of `uitsplitsing_waarde_label`).
#' @param title Titel voor de grafiek.
#' @param y_limit Bovengrens van de y-as.
#' @param data_labels Of de datapercantages bij de staven getoond worden.
#' @param label_position Positie van de datapercantages (`outEnd`, `inEnd`, ...).
#' @param chart_direction `verticaal` of `horizontaal`.
#' @param legend_position Positie van de legenda, of `""` voor geen legenda.
#' @param sort_x Sorteervolgorde van de x-as: `waarde` (voorkomensorde),
#'   `oplopend` of `aflopend`.
#' @param tick_label Positie van de tick labels (`nextTo`, `low`, `high`).
#'
#' @return Een `mschart`-object dat in een PowerPoint-dia geplaatst kan worden.
#' @keywords internal
build_ms_barchart <- function(
  data,
  title,
  y_limit = 1,
  data_labels = TRUE,
  label_position = "outEnd",
  chart_direction = "verticaal",
  legend_position,
  sort_x = c("waarde", "oplopend", "aflopend"),
  tick_label = "nextTo"
) {

  sort_x <- match.arg(sort_x)
  has_uitsplitsing <- all(!is.na(data$uitsplitsing_variabele))
  group_col <- if (has_uitsplitsing) "uitsplitsing_waarde_label" else "gebied_waarde_label"

  onderdrukt <- !is.na(data$show_pct) & !data$show_pct
  data$pct[onderdrukt] <- NA_real_
  data$pct_weighted[onderdrukt] <- NA_real_

  # x-as-volgorde via factor levels: mschart sorteert character kolommen anders.
  if (sort_x == "waarde") {
    x_order <- unique(data$waarde_label)
  } else {
    # Sorteersleutel: hoogste staaf (pct) binnen de categorie. Fully suppressed
    # categorien (-Inf) krijgen een deterministische plek zonder max()-waarschuwing.
    richting <- if (sort_x == "aflopend") dplyr::desc else identity
    x_order <- data |>
      dplyr::group_by(waarde_label) |>
      dplyr::summarise(
        sleutel = if (all(is.na(pct))) -Inf else max(pct, na.rm = TRUE),
        .groups = "drop"
      ) |>
      dplyr::arrange(richting(sleutel)) |>
      dplyr::pull(waarde_label)
  }
  # PowerPoint rendert bij horizontale diagrammen de eerste categorie onderaan.
  if (chart_direction == "horizontaal") x_order <- rev(x_order)

  # Legenda (serievolsorde) volgt de factor levels van de groepskolom.
  if (chart_direction == "horizontaal") {
    group_levels <- rev(unique(data[[group_col]]))
  } else {
    group_levels <- unique(data[[group_col]])
  }

  data$waarde_label <- factor(data$waarde_label, levels = x_order)
  data[[group_col]] <- factor(data[[group_col]], levels = group_levels)

  groups <- levels(data[[group_col]])

  mschart::ms_barchart(
    data,
    x = "waarde_label",
    y = "pct",
    group = group_col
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