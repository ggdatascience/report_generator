generate_content <- function(slide_config, report_config, data = NULL) {
  
  type <- slide_config$type

  switch(type,
    barchart = build_ms_barchart(data, title = slide_config$omschrijving),
    datum    = get_current_date(),
    tekst    = slide_config$omschrijving
  )

}