add_slide <- function(template, slide_name, master = "Rapportage") {
  
  officer::add_slide(template, slide_name, master)
  
}

add_slide_content <- function(template, content, slide_id, placeholder_id) {
  
  officer::on_slide(x = template, index = slide_id) |>
    officer::ph_with(value = content, location = officer::ph_location_label(ph_label = placeholder_id))
  
}

create_report <- function(report_row, slide_config, report_data, weergave, output_dir) {

  pptx <- officer::read_pptx(file.path(TEMPLATES_DIR, report_row$bestandsnaam_template))

  # weergave_tabblad <- weergave |>
  #     dplyr::filter(tabblad_id == report_row$tabblad_id) |>
  #     dplyr::mutate(
  #       slide_id = as.numeric(slide_id),
  #       limiet_y_as = as.numeric(limiet_y_as)
  #     )

  #   plan <- slide_config |>
  #       dplyr::distinct(slide_id, placeholder_id, type, omschrijving) |>
  #       dplyr::mutate(slide_id = as.numeric(slide_id)) |>
  #       dplyr::left_join(weergave_tabblad, by = c("slide_id", "placeholder_id")) |>
  #       tidyr::replace_na(WEERGAVE_DEFAULTS)

  for (slide_name in get_slide_names(slide_config)) {
      pptx <- add_slide(pptx, slide_name)
    }

  # for (i in seq_len(nrow(plan))) {
  #     element <- plan[i, ]
  #     data    <- get_content_data(report_data, slide_config, element$slide_id, element$placeholder_id)
  #     content <- generate_content(element, data)
  #     pptx <- add_slide_content(pptx, content, element$slide_id, element$placeholder_id)
  #   }

  print(pptx, file.path(output_dir, report_row$bestandsnaam_rapportage))
}

create_reports <- function(config, results, output_dir) {

  create_dir(output_dir)

  weergave <- config$weergave

  purrr::walk(seq_len(nrow(config$rapportages)), function(i) {
    report_row <- config$rapportages[i, ]
    slide_config <- config[[report_row$tabblad_id]]
    report_data <- get_report_data(results, config$gebiedsniveaus, report_row$rapportage_id)

    tryCatch(
      create_report(report_row, slide_config, report_data, weergave, output_dir),
      error = function(e) {
        cli::cli_alert_warning("Rapportage {report_row$rapportage_id} failed: {conditionMessage(e)}")
      }
    )
  })
}
