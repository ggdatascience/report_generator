generate_content <- function(element, data) {

  type <- element$type

  # Switch matches config `type` values exactly ("inhoudsopgave", not "tekst").
  switch(type,
    staafgrafiek  = build_ms_barchart(data, title = element$omschrijving),
    datum         = get_current_date(),
    inhoudsopgave = element$omschrijving,
    cli::cli_abort("Onbekend type {type} voor placeholder {element$placeholder_id}")
  )

}