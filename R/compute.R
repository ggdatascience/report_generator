create_computation_plan <- function(data_config, gebiedsniveau_config, slide_configs) {
  
  data_config_selection <- data_config |> 
    dplyr::select(data_id, tijd_variabele)
  
  gebiedsniveau_config_distinct <- gebiedsniveau_config |>
    dplyr::distinct(data_id, gebiedsniveau_id, gebied_variabele, weegfactor_gebied, .keep_all = FALSE)

  combined_slide_configs <- dplyr::bind_rows(slide_configs)
  
  combined_slide_configs |>
    dplyr::left_join(data_config_selection, by = "data_id") |>
    dplyr::left_join(gebiedsniveau_config_distinct, by = c("data_id", "gebiedsniveau_id")) |>
    dplyr::filter(!is.na(variabele), variabele != "") |>
    dplyr::mutate(
      weegfactor_variabele =  dplyr::case_when(
        weging_type == "indicator" ~ weegfactor_indicator,
        weging_type == "gebied" ~ weegfactor_gebied,
        TRUE ~ NA_character_
      )
    ) |>
    dplyr::select(data_id, variabele, uitsplitsing_variabele, gebiedsniveau_id, gebied_variabele, tijd_variabele, tijd_waarde, weegfactor_variabele)  |>
    dplyr::distinct()
  
}

compute_counts <- function(data, group_vars, weight_variable = NULL) {
  
  has_weight <- !is.null(weight_variable) && !is.na(weight_variable)
  
  vars <- c(group_vars, if (has_weight) weight_variable) |>
    unique()
  
  data |>
    dplyr::select(dplyr::all_of(vars)) |>
    dplyr::filter(!dplyr::if_any(dplyr::all_of(group_vars), is.na)) |>
    dplyr::group_by(dplyr::across(dplyr::all_of(group_vars))) |>
    dplyr::summarise(
      n = dplyr::n(),
      n_weighted = if (has_weight) sum(.data[[weight_variable]]) else NA_real_,
      .groups = "drop")
  
}

compute_all_counts <- function(data_list, computation_plan, labels_config = NULL) {

  purrr::pmap(
    computation_plan,
    \(slide_id, placeholder_id, data_id, variabele, waarde,
      uitsplitsing_variabele, gebiedsniveau_id, gebied_variabele, tijd_variabele,
      tijd_waarde, weegfactor_variabele) {
      
      data <- data_list[[data_id]]
      
      if (!is.na(tijd_waarde)) {
        data <- dplyr::filter(data, .data[[tijd_variabele]] == tijd_waarde)
      }
      
      group_vars <- c(variabele, uitsplitsing_variabele, gebied_variabele) |>
        purrr::keep(~ !is.na(.x) && .x != "")
      
      variabele_label <- labelled::var_label(data[[variabele]])
      
      compute_counts(data, group_vars, weegfactor_variabele) |>
        format_counts(variabele, variabele_label, uitsplitsing_variabele, gebied_variabele, gebiedsniveau_id, labels_config, tijd_waarde)
      
    }
  ) |>
    dplyr::bind_rows()
  
}



format_counts <- function(counts, variabele, variabele_label, uitsplitsing_variabele, gebied_variabele, gebiedsniveau_id, labels_config = NULL, tijd_waarde = NA_real_) {
  
  has_uitsplitsing <- !is.na(uitsplitsing_variabele)
  
  rename_map <- c(
    waarde = variabele,
    gebied_waarde = gebied_variabele,
    uitsplitsing_waarde = if (has_uitsplitsing) uitsplitsing_variabele else NULL
  )
  
  counts |>
    dplyr::mutate(
      variabele = variabele,
      variabele_label = variabele_label,
      gebied_variabele = gebied_variabele,
      gebiedsniveau_id = gebiedsniveau_id,
      uitsplitsing_variabele = uitsplitsing_variabele,
      tijd_waarde = tijd_waarde,
    ) |>
    dplyr::rename(!!!rename_map) |>
    dplyr::mutate(
      waarde_label = labelled::to_character(waarde),
      gebied_waarde_label = labelled::to_character(gebied_waarde),
      uitsplitsing_waarde_label = if (has_uitsplitsing) labelled::to_character(uitsplitsing_waarde) else NA_character_,
      waarde = as.integer(waarde),
      gebied_waarde = as.integer(gebied_waarde),
      uitsplitsing_waarde = if (has_uitsplitsing) uitsplitsing_waarde else NA_integer_) |>
    haven::zap_labels() |>
    apply_config_labels(labels_config) |>
    dplyr::select(
      variabele, variabele_label, waarde, waarde_label, gebied_variabele, gebiedsniveau_id, gebied_waarde, gebied_waarde_label,
      uitsplitsing_variabele, uitsplitsing_waarde, uitsplitsing_waarde_label, tijd_waarde, n, n_weighted)
  
}


compute_all_percentages <- function(counts) {
  
  counts |>
    dplyr::group_by(variabele, gebied_variabele, gebied_waarde, uitsplitsing_variabele, uitsplitsing_waarde) |>
    dplyr::mutate(
      n_total = sum(n),
      pct = n / n_total,
      pct_weighted = n_weighted / sum (n_weighted)) |>
    dplyr::ungroup() |>
    dplyr::mutate(
      show_pct = n >= MIN_CELL_N & n_total >= MIN_SUBGROUP_N
    )
  
}
