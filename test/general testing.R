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

slide_configs$slides |> View()
counts[1:5,]

config$labels


report_data <- get_report_data(results, config$gebiedsniveaus, report_id = "Zandwijk")

View(get_placeholder_data(report_data, get_slide_config_by_tab(config, "slides Zandwijk"), slide_id = 4, placeholder_id = "Grafiek 1"))

