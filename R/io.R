#' Inlezen van een SPSS-dataset (.sav)
#'
#' Leest een SPSS-bestand in als een tibble. Optioneel worden door de gebruiker
#' gedefinieerde missings (user-na) bewaard als `haven`-missings in plaats van
#' als `NA`.
#'
#' @param path Bestandspad naar het .sav-bestand.
#' @param user_na Wordt doorgegeven aan [haven::read_sav()]: `TRUE` bewaart
#'   door de gebruiker gedefinieerde missings als `haven::na_values`.
#' @param variables Optioneel vector met te lezen kolomnamen. `NULL` leest alle kolommen.
#'
#' @return Een tibble met de SPSS-data.
#' @keywords internal
read_sav_data <- function(path, user_na = TRUE, variables = NULL) {
  
  if (is.null(variables)) {
    haven::read_sav(path, user_na = user_na)
  } else {
    haven::read_sav(path, user_na = user_na, col_select = dplyr::all_of(variables))
  }
  
}

#' Ophalen van kolomnamen uit een SPSS-dataset
#'
#' Leest alleen de metadata van het bestand in (regels worden niet gelezen) en
#' geeft de kolomnamen terug. Handig voor het controleren van config bestanden
#' zonder de volledige dataset te laden.
#'
#' @param path Bestandspad naar het .sav-bestand.
#'
#' @return Een character-vector met de kolomnamen.
#' @keywords internal
read_sav_columns <- function(path) {
  names(haven::read_sav(path, n_max = 0))
}

#' Inlezen van meerdere Excel-werkbladen
#'
#' Leest de opgegeven tabbladen uit één .xlsx-bestand en geeft ze terug als een
#' lijst, met de tabbladnamen als lijstnamen.
#'
#' @param path Bestandspad naar het .xlsx-bestand.
#' @param sheetnames Character-vector met de te lezen tabbladnamen.
#'
#' @return Een lijst van tibbles, één per tabblad.
#' @keywords internal
read_xlsx_sheets <- function(path, sheetnames) {
  
  sheetnames |>
    purrr::map(~ readxl::read_xlsx(path, sheet = .x)) |>
    setNames(sheetnames)
  
}

#' Inlezen van een PowerPoint-sjabloon
#'
#' Leest een .pptx-sjabloon in zodat dia's kunnen worden aangepast en weggeschreven
#' met `officer`.
#'
#' @param path Bestandspad naar het .pptx-sjabloon.
#'
#' @return Een `pptx`-object voor gebruik met de `officer`-functies.
#' @keywords internal
load_ppt_template <- function(path) {
  
  officer::read_pptx(path)
  
}
