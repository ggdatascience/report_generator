#' Genereren van placeholder-content
#'
#' Maakt op basis van het placeholder-type de bijbehorende content aan: een
#' mschart-grafiek (`staafgrafiek`), de huidige datum (`datum`) of de
#' omschrijvingstekst (`inhoudsopgave`). Onbekende types veroorzaken een fout.
#'
#' @param element Lijst met de placeholder-instellingen uit de slide-config
#'   (type, omschrijving en optionele grafiekinstellingen).
#' @param data Tibble met de berekende resultaten voor deze placeholder.
#'
#' @return Een content-object dat door `officer` in de slide geplaatst kan
#'   worden: een `mschart`-object, een datum-tekst of een tekenreeks.
#' @keywords internal
generate_content <- function(element, data) {

  type <- element$type

  # Switch komt exact overeen met de `type`-waarden uit de configuratie.
  switch(type,
    staafgrafiek  = build_ms_barchart(
      data,
      title           = element$omschrijving,
      y_limit         = element$limiet_y_as,
      chart_direction = element$grafiek_richting,
      legend_position = element$legenda_positie,
      sort_x          = element$grafiek_sortering,
      tick_label      = element$grafiek_tick_label
    ),
    datum         = get_current_date(),
    inhoudsopgave = element$omschrijving,
    cli::cli_abort("Onbekend type {type} voor placeholder {element$placeholder_id}")
  )

}