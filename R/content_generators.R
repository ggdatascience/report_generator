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
  sort_x = c("waarde", "oplopend", "aflopend")
) {

  sort_x <- match.arg(sort_x)

  # Tick labels alleen tonen bij meer dan één label op de x-as; bij één label verbergen.
  # Geteld op waarde_label (de eigenlijke x-as), want variabele telt meerdere
  # rapportagegebieden per variabele als aparte waarden.
  # tick_label <- if (dplyr::n_distinct(data$waarde_label) > 1) "nextTo" else "none"
  tick_label <- "nextTo"
  has_uitsplitsing <- all(!is.na(data$uitsplitsing_variabele))
  group_col <- if (has_uitsplitsing) "uitsplitsing_waarde_label" else "gebied_waarde_label"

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
    # met de laagste hoogste staaf vooraan staat.
    richting <- if (sort_x == "aflopend") dplyr::desc else identity
    x_order <- data |>
      dplyr::group_by(waarde_label) |>
      dplyr::summarise(sleutel = max(pct), .groups = "drop") |>
      dplyr::arrange(richting(sleutel)) |>
      dplyr::pull(waarde_label)
    # Bij horizontale staafdiagrammen rendert PowerPoint de eerste categorie
    # onderaan. De volgorde wordt daarom volledig omgekeerd (voor zowol oplopend
    # als aflopend), zodat de visuele volgorde van boven naar onder overeenkomt
    # met de gekozen sorteervolgorde: oplopend = laag bovenaan, aflopend = hoog bovenaan.
    if (chart_direction == "horizontaal") x_order <- rev(x_order)
  }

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