#' Toepassen van label-overlay uit de config
#'
#' Vervangt de standaardlabels (uit SPSS-attributen) voor variabele-, gebieds-
#' en uitsplitsingswaarden door de labels uit het configuratie-tabblad "labels".
#' Sleutel: variabele + waarde. Ontbrekende matches laten het bestaande label staan.
#'
#' @param counts Tibble met telresultaten met kolomlabels
#'   (`waarde_label`, `gebied_waarde_label`, `uitsplitsing_waarde_label`).
#' @param labels_config Tibble met het labels-tabblad (`variabele`, `waarde`,
#'   `label`), of leeg/`NULL`.
#'
#' @return Tibble met eventueel aangepaste kolomlabels.
#' @keywords internal
apply_config_labels <- function(counts, labels_config) {

  if (is.null(labels_config) || nrow(labels_config) == 0) {
    return(counts)
  }

  labels <- labels_config |>
    dplyr::distinct(variabele, waarde, .keep_all = TRUE)

  counts |>
    replace_labels(labels, "variabele", "waarde", "waarde_label") |>
    replace_labels(labels, "gebied_variabele", "gebied_waarde", "gebied_waarde_label") |>
    replace_labels(labels, "uitsplitsing_variabele", "uitsplitsing_waarde", "uitsplitsing_waarde_label")

}

#' Vervangen van labels voor één variabele
#'
#' Vervangt `label_col` voor de variabele die in `variabele_col` staat, met
#' matching op (variabele, `waarde_col`). Rijen zonder match in de labels-tabel
#' houden hun bestaande label.
#'
#' @param data Tibble met de te vervangen kolomlabels.
#' @param labels Tibble met het labels-tabblad.
#' @param variabele_col Naam van de variabele-kolom in `data`.
#' @param waarde_col Naam van de waarde-kolom in `data`.
#' @param label_col Naam van de te vervangen labelkolom in `data`.
#'
#' @return Tibble met vervangen (of ongewijzigde) labels.
#' @keywords internal
replace_labels <- function(data, labels, variabele_col, waarde_col, label_col) {

  var_naam <- data[[variabele_col]][[1]]

  labels_for_variable <- labels |>
    dplyr::filter(variabele == var_naam)

  if (nrow(labels_for_variable) == 0) {
    return(data)
  }

  nieuwe_labels <- labels_for_variable$label[
    match(data[[waarde_col]], labels_for_variable$waarde)
  ]

  data |>
    dplyr::mutate(!!label_col := dplyr::coalesce(nieuwe_labels, .data[[label_col]]))

}