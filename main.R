# Environment leegmaken
rm(list = ls())

# Functies laden ---------------------------------------------------------
list.files(path = 'R',
           pattern = "\\.R$", 
           recursive = T,
           full.names = TRUE) |>
  purrr::walk(source)

# Instellingen -----------------------------------------------------------
MIN_SUBGROUP_N <- 30
MIN_CELL_N <- 5

GLOBAL_FONT <- "Century Gothic"
COLOR_PALETTE <- c('#4450C6', '#FABD15', '#FF6200', '#36B03F', '#E3032C', '#6EA6FF')

# Rapportages genereren en opslaan ---------------------------------------
run_report_pipeline(config_path = CONFIG_PATH)

run_report_pipeline(config_path = "test/Configuratie met fouten in config.xlsx")
run_report_pipeline(config_path = "test/Configuratie met fouten in data.xlsx")