validate_all_present <- function(required, available, label = "elementen") {
  
  missing_elements <- setdiff(required, available)
  
  if (length(missing_elements) > 0) {
    
    rlang::abort(
      message = paste("De volgende", label, "ontbreken:", paste(missing_elements, collapse = ", "))
    )
    
  }
  
  invisible(TRUE)
  
}

find_missing_elements <- function(required, available) {
  
  missing_elements <- setdiff(required, available)
  
  if (length(missing_elements) > 0) {
    
    return(missing_elements)
    
  }
  
  invisible(NULL)
  
}

assert_valid <- function(errors, context) {

  if (nrow(errors) > 0) {
    cli::cli_alert("{context}: fouten gevonden")
    cli::cat_line(knitr::kable(errors))
    cli::cli_abort("Validatie van {context} mislukt")
  }

  invisible(NULL)
}
