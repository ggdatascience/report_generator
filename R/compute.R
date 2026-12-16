#' Opstellen van het berekeningsplan
#'
#' Voegt de slide-configs samen met de databron- en gebiedsniveau-configuratie tot
#' één plan: per slide/placeholder welke variabele, gebieds-, tijd- en weegfactor-
#' kolom gebruikt moet worden. Rijen zonder variabele (niet-berekende placeholders)
#' worden gefilterd.
#'
#' @param data_config Tibble met databron-configuratie (o.a. `data_id`, `tijd_variabele`).
#' @param gebiedsniveau_config Tibble met gebiedsniveau-configuratie
#'   (`data_id`, `gebiedsniveau_id`, `gebied_variabele`, `weegfactor_gebied`).
#' @param slide_configs Lijst van tibble's met slide-configs per rapportage/tabblad.
#'
#' @return Tibble met kolommen `data_id`, `variabele`, `uitsplitsing_variabele`,
#'   `gebiedsniveau_id`, `gebied_variabele`, `tijd_variabele`, `tijd_waarde` en
#'   `weegfactor_variabele`, met dubbele regels verwijderd.
#' @keywords internal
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

#' Berekenen van aantallen per groep
#'
#' Telt de regels per combinatie van groepsvariabelen. Optioneel wordt een
#' weegfactor-som (`n_weighted`) mee berekend. Rijen met NA in één van de
#' groepsvariabelen worden weggefilterd.
#'
#' @param data Tibble met de te tellen data.
#' @param group_vars Character-vector met groepsvariabelen.
#' @param weight_variable Optioneel varnaam van de weegfactor.
#'
#' @return Tibble met kolommen `n` en `n_weighted`, één regel per
#'   groepsvariabele-combinatie.
#' @keywords internal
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

#' Berekenen van alle aantallen volgens het berekeningsplan
#'
#' Doorloopt het berekeningsplan en telt per slide/placeholder de aantallen,
#' eventueel gefilterd op `tijd_waarde` en gewogen met de ingestelde
#' weegfactor. De ruwe uitkomsten worden via `format_counts()` omgezet naar het
#' definitieve resultaatformaat.
#'
#' @param data_list Lijst met namen met geladen datasets, één per `data_id`.
#' @param computation_plan Tibble zoals geretourneerd door `create_computation_plan()`.
#' @param labels_config Optionele config-overlay voor kolomlabels.
#'
#' @return Tibble met de berekende aantallen per slide/placeholder.
#' @keywords internal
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



#' Opmaken van de telresultaten tot het definitieve formaat
#'
#' Verrijkt een `compute_counts()`-resultaat met variabele- en gebiedscontext,
#' vertaalt labelled waarden naar hun labels (`waarde_label` e.d.) en past de
#' config-overlay van labels toe. Kolommen worden hernoemd naar het
#' rapportageformaat (`waarde`, `gebied_waarde`, `uitsplitsing_waarde`).
#'
#' @param counts Tibble zoals geretourneerd door `compute_counts()`.
#' @param variabele Naam van de te tellen variabele.
#' @param variabele_label Label van de te tellen variabele (uit labelled metadata).
#' @param uitsplitsing_variabele Optionele variabele-naam voor uitsplitsing.
#' @param gebied_variabele Naam van de gebiedsvariabele.
#' @param gebiedsniveau_id ID van het gebiedsniveau.
#' @param labels_config Optionele config-overlay voor kolomlabels.
#' @param tijd_waarde De gefilterde jaarwaarde; `NA` wanneer niet op jaar gefilterd.
#'
#' @return Tibble in het definitieve resultaatformaat met labelkolommen en
#'   `n`/`n_weighted`.
#' @keywords internal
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


#' Berekenen van percentages op de telresultaten
#'
#' Berekent per variabele/gebied/uitsplitsingscombinatie het totaal (`n_total`),
#' het (ongewogen en gewogen) percentage per regel, en zet `show_pct` op `TRUE`
#' wanneer de cel grote genoeg is om te tonen (`MIN_CELL_N` en `MIN_SUBGROUP_N`).
#'
#' @param counts Tibble met telresultaten zoals geretourneerd door
#'   `compute_all_counts()`.
#'
#' @return Tibble met extra kolommen `n_total`, `pct`, `pct_weighted` en `show_pct`.
#' @keywords internal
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
