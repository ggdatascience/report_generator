# Voert de pipeline uit met error-case configuraties om te controleren of validatie
# de problemen meldt. Setup volgt main.R; uitvoeren vanaf de projectroot.

rm(list = ls())

list.files(path = 'R',
           pattern = "\\.R$",
           recursive = T,
           full.names = TRUE) |>
  purrr::walk(source)

MIN_SUBGROUP_N <- 30
MIN_CELL_N <- 5

GLOBAL_FONT <- "Century Gothic"
COLOR_PALETTE <- c('#4450C6', '#FABD15', '#FF6200', '#36B03F', '#E3032C', '#6EA6FF')

run_report_pipeline(config_path = "test/Configuratie met fouten in config.xlsx")
run_report_pipeline(config_path = "test/Configuratie met fouten in data.xlsx")

