validate_config <- function(config, required_tables = REQUIRED_TABLES) {
  
  validate_all_present(required_tables$rapportages, names(config$rapportages))
  validate_all_present(required_tables$data, names(config$data))
  validate_all_present(required_tables$gebiedsniveaus, names(config$gebiedsniveaus))
  validate_all_present(required_tables$labels, names(config$labels))
  validate_all_present(required_tables$weergave, names(config$weergave))
  
  config
  
}

load_config <- function(path, required_tables = REQUIRED_TABLES) {
  
  check_file_exists(path)
  
  sheetnames <- readxl::excel_sheets(path)
  
  validate_all_present(names(required_tables), sheetnames, "Configuratietabellen")
  
  config <- read_xlsx_sheets(path, sheetnames)
  
  validate_config(config, required_tables = required_tables)
  
}


validate_slide_config <- function(slide_config, required_columns = REQUIRED_SLIDE_CONFIG_COLUMNS) {
  
  validate_all_present(names(slide_config), required_columns)
  
  slide_config
  
}

validate_slide_configs <- function(slide_configs, required_columns = REQUIRED_SLIDE_CONFIG_COLUMNS) {
  
  slide_configs |>
    purrr::map(\(x) validate_slide_config(x, required_columns = required_columns))

}

validate_slide_configs(get_slide_configs(config))


get_file_paths <- function(config) {
  
  config[["data"]][["bestandsnaam_data"]]
  
}

get_file_extension <- function(filename) {
  
  stringr::str_extract(filename, "(?<=\\.)[^.]+$")
  
}
