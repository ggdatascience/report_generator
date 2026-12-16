#' Opzoeken van ontbrekende elementen
#'
#' Bepaalt welke vereiste elementen niet in de aanwezige set zitten.
#'
#' @param required Character-vector of list met vereiste elementen.
#' @param available Character-vector met aanwezige elementen.
#'
#' @return Character-vector met ontbrekende elementen, of `invisible(NULL)`
#'   wanneer alles aanwezig is.
#' @keywords internal
find_missing_elements <- function(required, available) {
  
  missing_elements <- setdiff(required, available)
  
  if (length(missing_elements) > 0) {
    
    return(missing_elements)
    
  }
  
  invisible(NULL)
  
}

#' Controleren van enum-waarden in een kolom
#'
#' Controleert of alle waarden in een kolom tot de toegestane waarden behoren.
#' Eén foutregel per problematische cel; `NA` en `""` worden overgeslagen —
#' behalve waar de enum `""` zelf toestaat (zoals `legenda_positie`).
#'
#' @param df Tibble met de te controleren kolom.
#' @param kolom Naam van de te controleren kolom.
#' @param geldig Character-vector met toegestane waarden.
#' @param tabblad De tabbladnaam voor de foutentabel.
#' @param context Optionele contextaanduiding; standaard `tabblad`.
#'
#' @return Tibble in validate-config-formaat met enum-afwijkingen; een lege
#'   tibble wanneer alles in orde is.
#' @keywords internal
check_enum <- function(df, kolom, geldig, tabblad, context = tabblad) {

  if (is.null(df) || nrow(df) == 0 || !kolom %in% names(df)) {
    return(tibble::tibble())
  }

  waarden <- df[[kolom]]
  ongeldig <- !is.na(waarden) & waarden != "" & !(waarden %in% geldig)

  if (!any(ongeldig)) {
    return(tibble::tibble())
  }

  df[ongeldig, ] |>
    dplyr::transmute(
      tabblad = tabblad,
      context = context,
      slide_id,
      placeholder_id,
      probleem = paste0("ongeldige waarde in kolom ", kolom),
      celwaarde = as.character(.data[[kolom]])
    )

}

#' Afbreken bij validatiefouten
#'
#' Toont de gevonden fouten als tabel en breekt af wanneer de foutentabel niet
#' leeg is.
#'
#' @param errors Tibble met validatiefouten; leeg betekent geslaagd.
#' @param context Omschrijving van de fase (bijv. "Configuratie").
#'
#' @return Invisible `NULL` wanneer `errors` leeg is; anders een fout.
#' @keywords internal
assert_valid <- function(errors, context) {

  if (nrow(errors) > 0) {
    cli::cli_alert("{context}: fouten gevonden")
    cli::cat_line(knitr::kable(errors))
    cli::cli_abort("Validatie van {context} mislukt")
  }

  invisible(NULL)
}
