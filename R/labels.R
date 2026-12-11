# Vervang standaardlabels (uit SPSS-attributen) door labels uit het configuratie-tabblad "labels".
# Sleutel: variabele + waarde. Ontbrekende matches laten het bestaande label staan.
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

# Vervang label_col voor de variabele die in variabele_col staat, matching op (variabele, waarde_col).
# Rijen zonder match in de labels-tabel houden hun bestaande label.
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