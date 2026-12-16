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
  chart_direction = "verticaal",
  legend_position,
  sort_x = c("waarde", "oplopend", "aflopend"),
  tick_label = "nextTo"
) {

  sort_x <- match.arg(sort_x)
  has_uitsplitsing <- all(!is.na(data$uitsplitsing_variabele))
  group_col <- if (has_uitsplitsing) "uitsplitsing_waarde_label" else "gebied_waarde_label"

  # Onderdrukte waarden (show_pct FALSE, o.b.v. MIN_CELL_N / MIN_SUBGROUP_N) worden
  # niet weggefilterd maar als lege plek getoond: pct = NA (geen staaf,
  # geen data-label). De categorie zelf blijft zichtbaar op de x-as.
  onderdrukt <- !is.na(data$show_pct) & !data$show_pct
  data$pct[onderdrukt] <- NA_real_
  data$pct_weighted[onderdrukt] <- NA_real_

  # Volgorde van de x-as bepalen. mschart sorteert character kolommen alfabetisch,
  # dus de gewenste volgorde wordt vastgelegd via factor levels.
  if (sort_x == "waarde") {
    # Volgorde van voorkomen in de data.
    x_order <- unique(data$waarde_label)
  } else {
    # Sorteersleutel: hoogste staaf (pct) binnen de categorie. Let op: som(pct) is
    # per categorie per definitie 1 (pct is een aandeel binnen de categorie), dus
    # sorteren op de som onderscheidt niets. Met uitsplitsing is de x-as-volgorde
    # gedeeld over alle groepen; "laag naar hoog" betekent dan dat de categorie
    # met de laagste hoogste staaf vooraan staat. Onderdrukte waarden (NA) sturen
    # de sortering niet: alleen niet-onderdrukte cellen tellen mee. Zijn alle
    # cellen van een categorie onderdrukt (pct allemaal NA), dan krijgt die
    # categorie -Inf als sorteersleutel: geen waarschuwing van max() en een
    # deterministische plek in de volgorde.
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
  # Bij horizontale staafdiagrammen rendert PowerPoint de eerste categorie
  # onderaan. De volgorde wordt daarom volledig omgekeerd (voor elke sorteervolgorde:
  # "waarde", oplopend en aflopend), zodat de visuele volgorde van boven naar onder
  # respectievelijk de data-orde of de gekozen sorteervolgorde weerspiegelt.
  if (chart_direction == "horizontaal") x_order <- rev(x_order)

  # Legenda (serievolsorde) volgt de factor levels van de groepskolom:
  # bij een verticale grafiek van boven naar onder, bij een horizontale grafiek
  # van links naar rechts.
  if (chart_direction == "horizontaal") {
    group_levels <- rev(unique(data[[group_col]]))
  } else {
    group_levels <- unique(data[[group_col]])
  }

  data$waarde_label <- factor(data$waarde_label, levels = x_order)
  data[[group_col]] <- factor(data[[group_col]], levels = group_levels)

  # Kleuren volgen de volgorde van de legenda (factor levels).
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