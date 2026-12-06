# Preview-test for build_ms_barchart(). Setup mirrors main.R; run from the project root.
# Print with preview = TRUE to render the chart interactively (Positron/RStudio viewer).

list.files(path = 'R', pattern = "\\.R$", full.names = TRUE) |>
  purrr::walk(source)

# Data with uitsplitsing filled in -> grouped by uitsplitsing_waarde_label
data_split <- tibble::tribble(
  ~waarde_label, ~pct, ~uitsplitsing_variabele, ~uitsplitsing_waarde_label, ~gebied_waarde_label,
  "Antwoord A",  0.55, "Sekse",                 "Mannen",                   "Landelijk",
  "Antwoord B",  0.30, "Sekse",                 "Mannen",                   "Landelijk",
  "Antwoord C",  0.15, "Sekse",                 "Mannen",                   "Landelijk",
  "Antwoord A",  0.45, "Sekse",                 "Vrouwen",                  "Landelijk",
  "Antwoord B",  0.35, "Sekse",                 "Vrouwen",                  "Landelijk",
  "Antwoord C",  0.20, "Sekse",                 "Vrouwen",                  "Landelijk"
)

# Data without uitsplitsing -> grouped by gebied_waarde_label
data_no_split <- data_split |>
  dplyr::mutate(uitsplitsing_variabele     = NA_character_,
                uitsplitsing_waarde_label  = NA_character_)

chart_split    <- build_ms_barchart(data_split,    title = "Met uitsplitsing")
chart_no_split <- build_ms_barchart(data_no_split, title = "Zonder uitsplitsing")

print(chart_split,    preview = TRUE)
print(chart_no_split, preview = TRUE)