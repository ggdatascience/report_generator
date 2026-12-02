validate_config <- function(config, required_tables = REQUIRED_TABLES) {
  
  purrr::map_dfr(names(required_tables), \(tabblad) {
    if (is.null(config[[tabblad]])) {
      tibble::tibble(
        tabblad = tabblad, 
        probleem = "sheet ontbreekt")
    } else {
      missing <- find_missing_elements(required_tables[[tabblad]], names(config[[tabblad]]))
    if (!is.null(missing)) {
        tibble::tibble(
          tabblad = tabblad, 
          probleem = "kolom ontbreekt", 
          ontbrekende_kolom = missing)
    }
}
  })

}

load_config <- function(path) {

  check_file_exists(path)

  sheetnames <- readxl::excel_sheets(path)

  read_xlsx_sheets(path, sheetnames)

}

validate_slide_configs <- function(slide_configs, required_columns = REQUIRED_SLIDE_CONFIG_COLUMNS) {

  purrr::map_dfr(names(slide_configs), \(tabblad_id) {
    missing <- find_missing_elements(required_columns, names(slide_configs[[tabblad_id]]))
    if (!is.null(missing)) {
      tibble::tibble(
        tabblad = tabblad_id,
        probleem = "kolom ontbreekt",
        ontbrekende_kolom = missing
      )
    }
  })

}

