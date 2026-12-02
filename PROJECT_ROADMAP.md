# Project Roadmap

Leest een Excel-configuratie met rapporten, slides, databronnen en weergave-instellingen.
Berekent gewogen en ongewogen aantallen en percentages per slide op basis van .sav/.xlsx-data.
Rendert de resultaten in .pptx-rapporten met tekst en mschart-grafieken via officer.

## Phase 1: Consolidate Codebase (af)

- [x] constants.R met REQUIRED_TABLES, WEGING_TYPES, GRAFIEK_RICHTINGEN
- [x] README met volledige kolomdocumentatie
- [x] **Remove dead code:**
  - validate.R: verwijder duplicate load_config, validate_config, return_missing_elements
  - io.R: verwijder stray read_sav_data( data/data.sav) op laatste regel
- [x] **Fix naming mismatch:** config.R en validate.R refereren naar REQUIRED_CONFIG_TABLES -> moet REQUIRED_TABLES zijn
- [x] **Fix constants.R schema:** rapportages kolom tabblad_slideconfiguratie -> tabblad_id; weergave mist tabblad_id
- [x] **Fix compute.R:** na.omit() op character vector is wrong; vars moet alleen unique() zijn
- [x] **Fix data.R:** load_data() negeert variables, moet dispatchen op extensie (.sav vs .xlsx)
- [x] Establish single entry point: run_report_pipeline(config_path) in execute.R
- [x] **Fix io.R:** read_sav_data parameter cols -> variables (match call sites)
- [x] **Fix config.R:** get_file_paths replaced by get_data_file_plan (helpers.R); validate_slide_configs now takes (slide_configs, required_columns)
- [x] Add cli to REQUIRED_PACKAGES in constants.R

## Phase 2: Finalize Config Schema & Validation

- [ ] Define type column values (e.g., barchart, datum, tekst) and add to constants.R
- [ ] Define legenda_positie allowed values and add to constants.R
- [ ] Implement validate_config() fully:
  - [x] Required columns per sheet (via REQUIRED_TABLES)
  - [ ] Enum checks: weging_type in WEGING_TYPES, grafiek_richting in GRAFIEK_RICHTINGEN
  - [ ] Cross-references:
    - rapportages.tabblad_id -> exists as sheet in config
    - slides.data_id -> exists in data sheet
    - slides.(data_id, gebiedsniveau_id) -> exists in distinct(gebiedsniveaus) (use anti_join)
    - weergave.tabblad_id -> exists as sheet in config
  - [ ] Uniqueness: rapportage_id, data_id, (slide_id, placeholder_id) per tabblad
- [x] Validation returns list of errors (not stop() per error) -> user sees all at once (assert_valid)
- [ ] Create reference config/config.xlsx that passes validation

## Phase 3: Build the Computation Engine

- [x] create_report_plan(config) -> tibble with one row per unique computation
  - [x] Join slides with distinct(gebiedsniveaus) on c(data_id, gebiedsniveau_id)
  - [x] case_when for weegfactor_variabele based on weging_type
  - [x] Filter out rows without variabele (static slides)
  - [x] dplyr::distinct() final dedup
- [x] Implement compute_counts(data, variabele, waarde, uitsplitsing_variabele, weegfactor, filters) -> tibble
  - Unweighted: filter(...) |> summarise(n = n())
  - Weighted: filter(...) |> summarise(n_weighted = sum(weegfactor))
- [x] Implement compute_all_counts(plan, data) -> pmap over report_plan
  - [x] Filter on tijd_waarde (tijd_variabele == tijd_waarde)
  - [x] Group by variabele + uitsplitsing_variabele + gebied_variabele
  - [x] Add labels from labelled doubles (haven::labels)
- [x] Implement compute_all_percentages(counts) -> pct, pct_weighted, show_pct (MIN_CELL_N / MIN_SUBGROUP_N)
- [x] Handle uitsplitsing_variabele: group_var in compute_counts -> one row per level
- [x] Handle tijd_waarde: filter on tijd_variabele (in compute_all_counts)
- [x] Handle gebiedsniveau: group_var (not filter) -> counts per geographic level
- [ ] Override labels with config (after labelled doubles)
- [x] Rename dynamic columns to standardized names via format_counts
- [ ] Unit test each compute function with data/fake_data.R

## Phase 4: Build Template Rendering (officer + mschart)

- [x] Chart engine switched from ggplot2 to mschart (native .pptx charts, not images)
- [x] content.R: generate_content dispatches on type (barchart, datum, tekst)
- [x] content_generators.R: build_ms_barchart, get_current_date
- [x] layout.R: build_chart_theme, apply_chart_style (font, legend, axes, data labels)
- [x] ppt_builder.R: add_slide, add_slide_content, create_report skeleton
- [ ] Wire create_report: load template from config (bestandsnaam_template), not hardcoded
- [ ] Use bestandsnaam_rapportage for output filename (currently hardcoded 'my_presentation.pptx')
- [ ] Respect weergave settings: limiet_y_as, grafiek_richting, legenda_positie
- [ ] Handle NA/missing: show n.v.t. or blank
- [ ] Test with minimal 2-slide template

## Phase 5: Wire Up the Pipeline

- [x] run_report_pipeline(config_path) skeleton:
  - [x] check_required_packages()
  - [x] load_config() + validate_config() + validate_slide_configs() (combined via assert_valid)
  - [x] get_required_variables(config)
  - [x] validate_data_files(config, required_variables, data_dir)
  - [x] load_all_data(config, required_variables, data_dir)
  - [x] create_computation_plan(config$data, config$gebiedsniveaus, slide_configs)
  - [x] compute_all_counts(data_list, computation_plan)
  - [x] compute_all_percentages(counts)
  - [x] create_report() called (skeleton: adds slides, prints to file)
  - [ ] For each rapportage:
    - a. Load template from config (bestandsnaam_template)
    - b. For each slide row: get_slide_data -> generate_content -> add_slide_content
    - c. Save to output/ with bestandsnaam_rapportage
  - [ ] write_report_log()
- [x] Progress reporting (cli::cli_progress_step per phase)
- [ ] Error isolation: one bad report doesn't kill the batch

## Phase 6: Testing

- [ ] Unit tests: compute (count, percentage, weighted, unweighted, uitsplitsing)
- [ ] Unit tests: validation (missing columns, bad enums, broken cross-refs)
- [ ] Integration: small .sav + 1-slide template -> verify output .pptx
- [ ] Edge cases: empty data, all-NA, weight = 0, single-level factor

## Phase 7: Documentation & Polish

- [ ] README: install, minimal example, config reference (mostly done)
- [ ] Working end-to-end example with fake data
- [ ] Consistent language in error messages (pick Dutch or English)
- [ ] DESCRIPTION file if installable package
- [ ] Move data/fake_data.R to inst/testdata/ or remove

## Phase 8: Performance (defer until needed)

- [ ] Pre-filter data by tijd_waarde + gebiedsniveau once per report
- [ ] Parallelise across reports if N > 50
- [ ] Profile with real data to confirm acceptable runtime

## Known Issues

- [ ] `ggplot2` in REQUIRED_PACKAGES but unused (charts are mschart)
- [ ] `create_reports` in ppt_builder.R calls `create_report(report_id = .x, config)` but `create_report` signature is `(report_data, report_config, slide_config)` — args don't match
- [ ] `create_report` hardcodes template path and output filename (`my_presentation.pptx`)
- [ ] `main.R` runs pipeline twice (test configs) then re-runs steps manually — should be cleaned up
- [ ] `get_slide_config` in helpers.R takes `config` + `report_config` but `create_report` passes `slide_config` directly — redundant indirection
- [ ] No unit tests; test/ only has error-case xlsx configs
- [ ] `build_ms_barchart` hardcodes `pct` column and `0%` format — won't work for non-percentage charts
