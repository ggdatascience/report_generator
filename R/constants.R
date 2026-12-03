# Packages die geinstalleerd moeten zijn om het script uit te kunnen voeren
REQUIRED_PACKAGES <- c("cli", "dplyr", "ggplot2", "haven", "knitr", "labelled", "mschart", "officer", "purrr", "rlang", "readxl", "tidyr")

# Pad-constanten
CONFIG_PATH <- "config/Configuratie OKO figurenboek.xlsx"
TEMPLATES_DIR <- "templates"
OUTPUT_DIR <- "output"
DATA_DIR <- "data"

# Verwachte schema per tabblad
REQUIRED_TABLES <- list(
  rapportages = c("rapportage_id", "bestandsnaam_rapportage",
                  "bestandsnaam_template", "tabblad_id"),
  data = c("data_id", "bestandsnaam_data", "tijd_variabele"),
  gebiedsniveaus = c("rapportage_id", "data_id", "gebiedsniveau_id",
                     "gebied_variabele", "gebied_waarde",
                     "gebied_naam", "weegfactor_gebied"),
  labels = c("variabele", "waarde", "label"),
  weergave = c("tabblad_id", "slide_id", "placeholder_id", "limiet_y_as",
               "grafiek_richting", "legenda_positie")
)

REQUIRED_SLIDE_CONFIG_COLUMNS <- c("slide_id", "slide_indeling", "placeholder_id", "omschrijving", "type",
                                   "variabele", "waarde", "uitsplitsing_variabele",
                                   "data_id", "gebiedsniveau_id", "tijd_waarde",
                                   "weging_type", "weegfactor_indicator")

# Geldige waarden (Enums)
WEGING_TYPES <- c("gebied", "indicator", "ongewogen")
GRAFIEK_RICHTINGEN <- c("verticaal", "horizontaal")

# Standaardwaarden voor weergave-instellingen (fallback bij ontbrekende rij)
WEERGAVE_DEFAULTS <- list(
  limiet_y_as = 1,
  grafiek_richting = "verticaal",
  legenda_positie = "b"
)

create_reports <- function(config, data_list, output_dir) {
  weergave <- config$weergave

  purrr::walk(config$rapportages, function(rpt) {
    slide_config <- config$slides[[rpt$tabblad_id]]

    tryCatch(
      create_report(rpt, slide_config, data_list, weergave, output_dir),
      error = function(e) {
        cli::cli_alert_warning("Rapportage {rpt$rapportage_id} failed: {conditionMessage(e)}")
      }
    )
  })
}

