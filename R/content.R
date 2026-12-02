generate_content <- function(report_config, slide_config, data = NULL) {
  
  switch(type,
         barchart = build_ms_barchart(data, title = config$slides$omschrijving, tick_label = tick_label),
         datum = get_current_date(),
         tekst = config$slides$omschrijving)
  
}
