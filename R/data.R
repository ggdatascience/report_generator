#' Valideren van variabelen in een databestand
#'
#' Controleert of het opgegeven .sav-bestand de vereiste variabelen bevat.
#'
#' @param file_name Bestandsnaam van het databestand (binnen `data_dir`).
#' @param required_variables Character-vector met vereiste variabelen.
#' @param data_dir Map met de databestanden. Standaard `DATA_DIR`.
#'
#' @return Character-vector met de ontbrekende variabelen, of `NULL` wanneer
#'   alles aanwezig is.
#' @keywords internal
validate_data_variables <- function(file_name, required_variables, data_dir = DATA_DIR) {
  
  available_variables <- read_sav_columns(file.path(data_dir, file_name))
  find_missing_elements(required_variables, available_variables)
  
}

#' Valideren van alle databestanden
#'
#' Controleert per data-entry in de config of het bijbehorende databbestand de
#' vereiste variabelen bevat, en verzamelt de ontbrekende variabelen per entry.
#'
#' @param config Ingelezen workbook-configuratie.
#' @param required_variables Character-vector met de global vereiste variabelen.
#' @param data_dir Map met de databestanden. Standaard `DATA_DIR`.
#'
#' @return Tibble met kolommen `data_id`, `bestandsnaam_data`, `probleem` en
#'   `ontbrekende_variabele`; leeg wanneer alles in orde is.
#' @keywords internal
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

#' Inlezen van één databestand
#'
#' Leest een .sav-bestand in, eventueel beperkt tot de opgegeven variabelen.
#'
#' @param path Bestandspad naar het .sav-bestand.
#' @param variables Optioneel vector met te lezen kolomnamen; `NULL` leest alles.
#'
#' @return Tibble met de geladen data.
#' @keywords internal
load_data <- function(path, variables = NULL) {
  
  check_file_exists(path)
  read_sav_data(path, variables = variables)
  
}

#' Inlezen van alle databestanden uit de config
#'
#' Leest per data-entry in de config het bijbehorende .sav-bestand in, met de
#' daarvoor bepaalde variabelen.
#'
#' @param config Ingelezen workbook-configuratie.
#' @param required_variables Character-vector met de global vereiste variabelen.
#' @param data_dir Map met de databestanden. Standaard `DATA_DIR`.
#'
#' @return Lijst met namen met geladen datasets, op `data_id` gebaseerd.
#' @keywords internal
load_all_data <- function(config, required_variables, data_dir = DATA_DIR) {
  
  data_file_plan <- get_data_file_plan(config, required_variables)
  
  purrr::set_names(
    purrr::pmap(data_file_plan, \(data_id, bestandsnaam_data, variables) {
      load_data(file.path(data_dir, bestandsnaam_data), variables = variables)
    }),
    data_file_plan$data_id
  )
  
}