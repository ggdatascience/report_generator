# Error-case tests: valideert fout-configuraties uit test/fouten/ en vergelijkt
# de gemelde fouten met de verwachte fouten. Bouwt geen rapportages: dit script
# doorloopt alleen de validatiefasen van de pipeline. Setup volgt main.R;
# uitvoeren vanaf de projectroot.

rm(list = ls())

list.files(path = 'R',
           pattern = "\\.R$",
           recursive = T,
           full.names = TRUE) |>
  purrr::walk(source)

MIN_SUBGROUP_N <- 70
MIN_CELL_N <- 2

GLOBAL_FONT <- "Century Gothic"
COLOR_PALETTE <- c('#4450C6', '#FABD15', '#FF6200', '#36B03F', '#E3032C', '#6EA6FF')

# --- Helpers ----------------------------------------------------------------

# Doorloopt de validatiefasen van de pipeline (tot en met datavalidatie) zonder
# rapportages te bouwen.
capture_errors <- function(config_path) {
  config <- load_config(config_path)

  config_fouten <- bind_rows(
    validate_config(config),
    validate_slide_configs(get_slide_configs(config)),
    config$slide_config_errors,
    validate_weergave(config$weergave)
  )

  data_fouten <- validate_data_files(config, get_required_variables(config), DATA_DIR)

  list(config = config_fouten, data = data_fouten)
}

# Vergelijkt gevonden fouten met verwachte regels op de sleutelkolommen.
# Een lege tibble (0 cols) kan niet joinen; die tellen mee als "geen fouten gemeld".
vergelijk_fouten <- function(testnaam, gevonden, verwachte, sleutels) {

  if (ncol(gevonden) == 0) {
    gevonden <- tibble::as_tibble(
      stats::setNames(replicate(length(sleutels), character(), simplify = FALSE), sleutels)
    )
  }

  # Twee kanten vergelijken: verwachte zonder gevonden, en gevonden zonder verwachte.
  niet_gemeld <- dplyr::anti_join(verwachte, gevonden, by = sleutels)
  niet_verwacht <- dplyr::anti_join(gevonden, verwachte, by = sleutels)

  ok <- nrow(niet_gemeld) == 0 && nrow(niet_verwacht) == 0

  cli::cli_h2("{testnaam}: {if (ok) 'GESLAAGD' else 'GEFAALD'}")
  if (!ok) {
    if (nrow(niet_gemeld) > 0) {
      cli::cli_alert_danger("Verwachte fouten niet gemeld:")
      print(niet_gemeld)
    }
    if (nrow(niet_verwacht) > 0) {
      cli::cli_alert_danger("Onverwachte fouten gemeld:")
      print(niet_verwacht)
    }
  }
  ok
}

# --- Test 1: configuratiefouten (test/fouten/config.xlsx)
# Verwacht: twee ontbrekende kolommen, ontbrekende tijd_waarde, split-lengte-afwijking.
fouten <- capture_errors("test/fouten/config.xlsx")

verwachte_config <- tibble::tribble(
  ~tabblad,      ~probleem,
  "data",        "kolom ontbreekt",
  "slides",      "kolom ontbreekt",
  "slides",      "tijd_waarde ontbreekt",
  "slides",      "aantal variabelen en waarden is niet gelijk"
)

resultaat_config <- vergelijk_fouten(
  "test/fouten/config.xlsx (configuratie)",
  fouten$config, verwachte_config,
  sleutels = c("tabblad", "probleem")
)

# --- Test 2: databestanden-fout (test/fouten/data.xlsx)
# Configuratie is schoon; de datafile mist een variabele.
fouten_data <- capture_errors("test/fouten/data.xlsx")

verwachte_data <- tibble::tribble(
  ~data_id,         ~bestandsnaam_data, ~probleem,
  "DATA1",          "oko2026.sav",      "ontbrekende variabele"
)

resultaat_data <- vergelijk_fouten(
  "test/fouten/data.xlsx (databestanden)",
  fouten_data$data, verwachte_data,
  sleutels = c("data_id", "bestandsnaam_data", "probleem")
)

# --- Samenvatting
cli::cli_h1("Samenvatting error-case tests")
if (resultaat_config && resultaat_data) {
  cli::cli_alert_success("Alle error-case tests geslaagd")
} else {
  cli::cli_alert_danger("Een of meer error-case tests gefaald")
}