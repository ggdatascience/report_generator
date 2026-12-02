# Environment leegmaken
rm(list = ls())

# Functies laden ---------------------------------------------------------
list.files(path = 'R',
           pattern = "\\.R$", 
           recursive = T,
           full.names = TRUE) |>
  purrr::walk(source)

# Instellingen -----------------------------------------------------------
MIN_CELL_N <- 5
MIN_SUBGROUP_N <- 30

GLOBAL_FONT <- "Century Gothic"
COLOR_PALETTE <- c('#4450C6', '#FABD15', '#FF6200', '#36B03F', '#E3032C', '#6EA6FF')

# Rapportages genereren en opslaan ---------------------------------------
run_report_pipeline(config_path = CONFIG_PATH) |> View()


config <- load_config(CONFIG_PATH)
slide_configs <- validate_slide_configs(get_slide_configs(config))
required_variables <- get_required_variables(config)
validate_all_data_files(config, required_variables, DATA_DIR)
data_list <- load_all_data(config, required_variables, DATA_DIR)
computation_plan <- create_computation_plan(config)
counts <- compute_all_counts(data_list, computation_plan)
results <- compute_all_percentages(counts)


# Check inbouwen of filter resulteert in 0 rijen in data > error geven want dan komt jaar niet voor in de data

