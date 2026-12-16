find_missing_elements <- function(required, available) {
  
  missing_elements <- setdiff(required, available)
  
  if (length(missing_elements) > 0) {
    
    return(missing_elements)
    
  }
  
  invisible(NULL)
  
}

# Controleert of alle waarden in een kolom tot de toegestane waarden behoren.
# Eén foutregel per problematische cel; NA en "" worden overgeslagen (leeg is
# geen ongeldige waarde, behalve waar de enum "" zelf toestaat).
# Geeft een tibble in validate-config-formaat terug, of een lege tibble.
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

assert_valid <- function(errors, context) {

  if (nrow(errors) > 0) {
    cli::cli_alert("{context}: fouten gevonden")
    cli::cat_line(knitr::kable(errors))
    cli::cli_abort("Validatie van {context} mislukt")
  }

  invisible(NULL)
}
