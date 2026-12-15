# Bouwt één rapport-deck: voegt slides toe per distinct slide_id en vult elke placeholder.
build_report <- function(report) {

  pptx <- officer::read_pptx(
    file.path(TEMPLATES_DIR, report$report_row$bestandsnaam_template)
  )

  for (slide_id in unique(report$plan$slide_id)) {

    slide_rows <- report$plan |>
      dplyr::filter(slide_id == .env$slide_id)

    slide_name <- slide_rows$slide_indeling[1]

    pptx <- officer::add_slide(pptx, layout = slide_name)
    pptx <- officer::on_slide(pptx, index = slide_id)

    for (element in split(slide_rows, seq_len(nrow(slide_rows)))) {
      
      if (element$type == "slide") next

      data    <- get_placeholder_data(report$report_data, report$slide_config,
                                      element$slide_id, element$placeholder_id)
      content <- generate_content(element, data)

      pptx <- officer::ph_with(
        pptx,
        value    = content,
        location = officer::ph_location_label(ph_label = element$placeholder_id)
      )
    }
  }

  pptx
}

save_report <- function(report, output_dir) {

  create_dir(output_dir)

  print(
    build_report(report),
    target = file.path(output_dir, report$report_row$bestandsnaam_rapportage)
  )
}

# Door alle rapportages; een fout geeft een waarschuwing in plaats van de batch te stoppen.
build_all_reports <- function(config, results, output_dir) {
  
  create_dir(output_dir)
  
  purrr::walk(config$rapportages$rapportage_id, function(report_id) {
    
    start <- Sys.time()
    
    cli::cli_alert_info("Rapportage {report_id} maken...")
    
    tryCatch(
      save_report(prepare_report(config, results, report_id), output_dir),
      error = function(e) {
        cli::cli_alert_warning(
          "Rapportage {report_id} failed: {conditionMessage(e)}"
        )
      }
    )
    
    duur <- round(as.numeric(difftime(Sys.time(), start, units = "secs")), 1)
    
    cli::cli_alert_success("Rapportage {report_id} gemaakt [{duur}s]")
  })
}