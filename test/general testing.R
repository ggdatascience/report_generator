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


# Testen ------------------------------------------------------------------
config <- load_config("config/configuratie OKO figurenboek 2026.xlsx")
slide_configs <- get_slide_configs(config)
required_variables <- get_required_variables(config)
data_list <- load_all_data(config, required_variables, DATA_DIR)
computation_plan <- create_computation_plan(config$data, config$gebiedsniveaus, slide_configs)
counts <- compute_all_counts(data_list, computation_plan)
results <- compute_all_percentages(counts)

prepare_report(config, results, "Zandwijk")

build_slide_plan(slide_configs$slides, config$weergave) |> View()
config$slides |> View()
