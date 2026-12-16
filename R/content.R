generate_content <- function(element, data) {

  type <- element$type

  # Switch komt exact overeen met de `type`-waarden uit de configuratie.
  switch(type,
    staafgrafiek  = build_ms_barchart(
      data,
      title           = element$omschrijving,
      y_limit         = element$limiet_y_as,
      chart_direction = element$grafiek_richting,
      legend_position = element$legenda_positie,
      sort_x          = element$grafiek_sortering,
      tick_label      = element$grafiek_tick_label
    ),
    datum         = get_current_date(),
    inhoudsopgave = element$omschrijving,
    cli::cli_abort("Onbekend type {type} voor placeholder {element$placeholder_id}")
  )

}