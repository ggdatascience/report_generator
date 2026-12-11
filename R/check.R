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
#' @examples
#' \dontrun{
#' # Controleer de standaard vereiste packages
#' check_required_packages()
#' }
#'
#' @export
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

check_file_exists <- function(path) {
  
  if (!file.exists(path)) {
    
    rlang::abort(message = paste("Controleer de opgegeven padnaam:", path, "is niet gevonden."))
    
  }
  
  invisible(TRUE)
  
}


