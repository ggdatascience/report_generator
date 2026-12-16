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
# Geeft per rapportage terug of deze geslaagd is, met bestandsnaam en foutmelding.
build_all_reports <- function(config, results, output_dir) {

  create_dir(output_dir)

  report_ids <- config$rapportages$rapportage_id

  cli::cli_progress_bar(
    name = "Rapportages maken en opslaan",
    total = length(report_ids)
  )

  purrr::map(report_ids, function(report_id) {

    bestandsnaam <- get_report_config(config, report_id)$bestandsnaam_rapportage

    tryCatch(
      {
        save_report(prepare_report(config, results, report_id), output_dir)

        cli::cli_progress_done()

        list(
          rapportage_id = report_id,
          gelukt = TRUE,
          bestandsnaam = bestandsnaam,
          fout = NULL
        )
      },
      error = function(e) {

        cli::cli_progress_done()

        cli::cli_alert_warning(
          "Rapportage {report_id} mislukt: {conditionMessage(e)}"
        )

        list(
          rapportage_id = report_id,
          gelukt = FALSE,
          bestandsnaam = bestandsnaam,
          fout = conditionMessage(e)
        )
      }
    )
  })
}