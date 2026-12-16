# Packages die geinstalleerd moeten zijn om het script uit te kunnen voeren
REQUIRED_PACKAGES <- c("cli", "dplyr", "haven", "knitr", "labelled", "mschart", "officer", "purrr", "rlang", "readxl", "tibble", "tidyr", "writexl")

# Pad-constanten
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
               "grafiek_richting", "legenda_positie", "grafiek_sortering",
               "grafiek_tick_label")
)

REQUIRED_SLIDE_CONFIG_COLUMNS <- c("slide_id", "slide_indeling", "placeholder_id", "omschrijving", "type",
                                   "variabele", "waarde", "uitsplitsing_variabele",
                                   "data_id", "gebiedsniveau_id", "tijd_waarde",
                                   "weging_type", "weegfactor_indicator")

# Geldige waarden (Enums)
WEGING_TYPES <- c("gebied", "indicator", "ongewogen")
GRAFIEK_RICHTINGEN <- c("verticaal", "horizontaal")
GRAFIEK_SORTERINGEN <- c("waarde", "oplopend", "aflopend")
TYPE_WAARDEN <- c("staafgrafiek", "inhoudsopgave", "datum", "slide")
# "" betekent: geen legenda
LEGENDA_POSITIES <- c("l", "t", "r", "b", "")

# Enum-kolommen per tabblad: kolom -> geldige waarden.
ENUM_SLIDE_CONFIG <- list(
  type = TYPE_WAARDEN,
  weging_type = WEGING_TYPES
)

ENUM_WEERGAVE <- list(
  grafiek_richting = GRAFIEK_RICHTINGEN,
  legenda_positie = LEGENDA_POSITIES,
  grafiek_sortering = GRAFIEK_SORTERINGEN
)

# Standaardwaarden voor weergave-instellingen (fallback bij ontbrekende rij)
WEERGAVE_DEFAULTS <- list(
  limiet_y_as = 1,
  grafiek_richting = "verticaal",
  legenda_positie = "t",
  grafiek_sortering = "waarde",
  grafiek_tick_label = "nextTo"
)

