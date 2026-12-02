add_slide <- function(template, slide_name, master = "Rapportage") {
  
  officer::add_slide(template, slide_name, master)
  
}

add_slide_content <- function(template, content, slide_id, placeholder_id) {
  
  officer::on_slide(x = template, index = slide_id) |>
    officer::ph_with(value = content, location = officer::ph_location_label(ph_label = placeholder_id))
  
}

create_report <- function(report_data, report_config, slide_config) {
  
  
  
  template <- load_ppt_template("templates/template figurenboek oko.pptx")
  slide_config <- report_config$slide_config
  slide_names <- get_slide_names(clide_config)
  
  purrr::walk(slide_names, add_slide, template = template)
  
  
  print(template, target = "my_presentation.pptx")
  
}

create_reports <- function(data_list, config) {
  
  report_ids <- config$rapportages$rapportage_id
  
  purrr::map(
    report_ids,
    ~create_report(
      report_id = .x,
      config 
    )
  )
  
}

create_reports(data_list, config)




