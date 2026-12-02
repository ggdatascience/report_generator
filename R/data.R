validate_data_variables <- function(file_name, required_variables, data_dir = DATA_DIR) {
  
  available_variables <- read_sav_columns(file.path(data_dir, file_name))
  find_missing_elements(required_variables, available_variables)
  
}

validate_data_files <- function(config, required_variables, data_dir = DATA_DIR) {
  
  data_file_plan <- get_data_file_plan(config, required_variables)
  
  purrr::pmap(data_file_plan, \(data_id, bestandsnaam_data, variables) {

    missing <- validate_data_variables(bestandsnaam_data, variables, data_dir)
    
    if (!is.null(missing)) {
      tibble::tibble(
        data_id = data_id,
        bestandsnaam_data = bestandsnaam_data,
        probleem = "ontbrekende variabele",
        ontbrekende_variabele = missing
      )
    }
  }) |>
    dplyr::bind_rows()
  
}

load_data <- function(path, variables = NULL) {
  
  check_file_exists(path)
  read_sav_data(path, variables = variables)
  
}

load_all_data <- function(config, required_variables, data_dir = DATA_DIR) {
  
  data_file_plan <- get_data_file_plan(config, required_variables)
  
  purrr::set_names(
    purrr::pmap(data_file_plan, \(data_id, bestandsnaam_data, variables) {
      load_data(file.path(data_dir, bestandsnaam_data), variables = variables)
    }),
    data_file_plan$data_id
  )
  
}

