#' Controleer vereiste packages
#'
#' Controleert of alle vereiste packages geïnstalleerd zijn. Ontbreekt er een,
#' dan wordt een foutmelding met installatie-instructies gegenereerd.
#'
#' @param required_packages Character-vector met te controleren packagenamen.
#'   Standaard de globale variabele `REQUIRED_PACKAGES`.
#'
#' @return Invisible `TRUE` als alle packages geïnstalleerd zijn, anders wordt
#'   een fout gegenereerd.
#'
#' @keywords internal
check_required_packages <- function(required_packages = REQUIRED_PACKAGES) {
  
  missing_packages <- setdiff(required_packages, row.names(installed.packages()))
  
  if (length(missing_packages) > 0) {
    # Duidelijke, uitleggende foutmelding
    package_list <- paste(missing_packages, collapse = ", ")
    install_instructions <- paste(
      "De volgende packages zijn nodig maar niet geïnstalleerd:",
      package_list,
      "",
      "Installeer deze handmatig met:",
      "install.packages(c(\"", paste(missing_packages, collapse = "\", \""), "\"))",
      sep = "\n"
    )
    
    rlang::abort(install_instructions)
  }
  
  invisible(TRUE)
}

#' Controleren of een bestand bestaat
#'
#' Controleert of het opgegeven pad naar een bestaand bestand wijst. Bestaat het
#' niet, dan wordt een foutmelding gegenereerd.
#'
#' @param path Het te controleren bestandspad.
#'
#' @return Invisible `TRUE` als het bestand bestaat; anders wordt een fout
#'   gegenereerd.
#' @keywords internal
check_file_exists <- function(path) {
  
  if (!file.exists(path)) {
    
    rlang::abort(paste0("Bestand niet gevonden: ", path))
    
  }
  
  invisible(TRUE)
  
}


