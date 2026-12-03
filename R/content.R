generate_content <- function(element, data) {
  
  type <- element$type

  switch(type,
    barchart = build_ms_barchart(data, title = element$omschrijving,
                                  limiet_y_as = element$limiet_y_as,
                                  grafiek_richting = element$grafiek_richting,
                                  legenda_positie = element$legenda_positie),
    datum    = get_current_date(),
    tekst    = element$omschrijving
  )

}

