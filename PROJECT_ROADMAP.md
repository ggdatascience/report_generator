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

## Phase 1.5: Unnest Slide Configs (af)

- [x] Slide-configs kunnen meerdere waarden per cel bevatten (`;`-gescheiden) in `variabele`,
      `waarde`, `data_id`, `gebiedsniveau_id` en `tijd_waarde`
- [x] `unnest_slide_configs()` in config.R: splitst en trimt tekstkolommen, nest `tijd_waarde`
      row-wise mee (numeriek, dus niet te splitsen), coerceert `waarde` en `tijd_waarde` naar numeriek
- [x] Rijen zonder waarden blijven één regel met NA's (titel- en inhoudsopgaven)
- [x] `check_split_lengths()` meldt afwijkende lengtes van `variabele` vs `waarde` als fouten-tibble
      i.p.v. een abort; meegenomen in `assert_valid()` samen met de overige configuratiefouten.
      Alle slideconfiguratie-fouten hebben nu een `tabblad`-kolom met de naam van het
      slideconfiguratie-tabblad zelf, consistent met `validate_config()`
- [x] Eén variabele met meerdere waarden is toegestaan ("alle categorieën van deze variabele");
      `unnest_slide_configs()` tilt de variabele af over de waarden. Meerdere variabelen met één
      waarde blijft een fout
- [x] `load_config()` stelt `config$slide_configs` (named list per tabblad_id) en
      `config$slide_config_errors` beschikbaar; sheetnamen komen uit `rapportages$tabblad_id`
      (niet gehardcoded), met een abort als een tabblad_id niet in het workbook voorkomt
- [x] helpers.R: `get_slide_configs()` / `get_slide_config_by_tab()` lezen uit `config$slide_configs`
- [x] Documentatie: README-sectie "Meerdere waarden per regel"
- [x] Getest op beide config-workbooks (één slide-tabblad en twee slide-tabbladen) en op
      edge cases (meerdere waarden in `data_id`, spaties rond de scheiding, lengte-afwijking)
- [x] ~~**Config-nodig:** error-case config `test/Configuratie met fouten in config.xlsx`~~
      Vervangen: nieuwe error-case workbooks in `test/fouten/` (afgeleid van de actuele
      OKO-2026-config): `config.xlsx` (kolom ontbreekt x2, tijd_waarde ontbreekt,
      split-lengte-afwijking) en `data.xlsx` (variabele ontbreekt in datafile).
      Oude error-configs verwijderd.

## Phase 2: Finalize Config Schema & Validation

- [x] Define type column values (e.g., barchart, datum, tekst) and add to constants.R
      (`TYPE_WAARDEN`)
- [x] Define legenda_positie allowed values and add to constants.R
      (`LEGENDA_POSITIES`, "" = geen legenda)
- [ ] Type enforcement van alle kolommen op één plek als validatie: expliciet schema per
      tabblad/kolom ( naast REQUIRED_TABLES), centralized coercie in load_config()/validatiefase.
      Voorkomt readxl-type-inferentie-fallen (volledig lege kolom -> logisch NA, zoals bij
      grafiek_sortering) en maakt ad-hoc coercies in helpers.R/config.R overbodig; omvat de
      hieronder staande enum-checks.
- [ ] Implement validate_config() fully:
  - [x] Required columns per sheet (via REQUIRED_TABLES)
  - [x] Enum checks: weging_type in WEGING_TYPES, grafiek_richting in GRAFIEK_RICHTINGEN
        (via `check_enum()` in validate.R; `ENUM_SLIDE_CONFIG`/`ENUM_WEERGAVE` in constants.R;
        gedraaid op slide-configs in `validate_slide_configs()` en op weergave via
        `validate_weergave()`, beide in de pipeline gewired)
  - [ ] Cross-references:
    - rapportages.tabblad_id -> exists as sheet in config (nu afgehandeld in unnest_slide_configs: abort bij ontbrekend tabblad)
    - slides.data_id -> exists in data sheet
    - slides.(data_id, gebiedsniveau_id) -> exists in distinct(gebiedsniveaus) (use anti_join)
    - slides.tijd_waarde -> niet-NA voor berekeningsrijen (validate_slide_configs() in config.R;
      anders wordt er niet op jaar gefilterd in compute_all_counts())
    - weergave.tabblad_id -> exists in slide_configs (in de actuele config "configuratie OKO
      figurenboek 2026.xlsx" komen de sleutels overeen: alle 53 weergave-rijen gebruiken
      tabblad_id "slides", zoals in rapportages; alle 53 matchen op (slide_id, placeholder_id).
      De eerdere mismatch ("slides Zandwijk") betrof een ouder workbook)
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
- [x] show_pct doorgezet naar de grafiek-data: onderdrukte cellen (`show_pct == FALSE`,
      o.b.v. MIN_CELL_N / MIN_SUBGROUP_N) verschijnen niet als staaf maar als **lege plek**
      in de grafiek (`pct = NA` in `build_ms_barchart()`); de categorie zelf blijft zichtbaar
      op de x-as. `get_placeholder_data()` filtert niets meer; de resultatentabel bewaart alle
      rijen inclusief de `show_pct`-kolom. Betekenis van de lege plek voegt de gebruiker zelf
      toe in template/slide-tekst
- [x] Handle uitsplitsing_variabele: group_var in compute_counts -> one row per level
- [x] Handle tijd_waarde: filter on tijd_variabele (in compute_all_counts)
- [x] Handle gebiedsniveau: group_var (not filter) -> counts per geographic level
- [x] Override labels with config (after labelled doubles): `apply_config_labels()` in labels.R,
      called from `format_counts()` via `compute_all_counts(..., labels_config)`
- [x] Rename dynamic columns to standardized names via format_counts
- [ ] Unit test each compute function with data/fake_data.R

## Phase 4: Build Template Rendering (officer + mschart)

- [x] Chart engine switched from ggplot2 to mschart (native .pptx charts, not images)
- [x] content.R: generate_content dispatches on type (staafgrafiek, datum, inhoudsopgave)
- [x] content_generators.R: build_ms_barchart, get_current_date
- [x] build_ms_barchart: tick label positie configureerbaar via weergave-kolom `grafiek_tick_label`
      (standaard "nextTo"; opties: "nextTo", "none", "low", "high")
- [x] layout.R: build_chart_theme, apply_chart_style (font, legend, axes, data labels)
- [x] build_ms_barchart: x-as en legenda-volgorde via factor levels (mschart sorteert anders alfabetisch);
      `sort_x` parameter ("waarde" = volgorde van voorkomen, "aflopend"/"oplopend" = gesorteerd op
      totalen procent). Bij horizontale richting wordt de categorie-volgorde altijd omgedraaid
      (elke sorteervolgorde, want PowerPoint rendert de eerste categorie onderaan).
      Gewired naar weergave-kolom `grafiek_sortering`
      (REQUIRED_TABLES + WEERGAVE_DEFAULTS + GRAFIEK_SORTERING in constants.R; generate_content geeft
      `element$grafiek_sortering` door. **Config-nodig:** kolom `grafiek_sortering` toevoegen aan het
      weergave-tabblad in de config-workbooks (optioneel; ontbreekt de kolom niet in weergave zelf dan
      gebruikt replace_na(WEERGAVE_DEFAULTS) "waarde"). In "configuratie OKO figurenboek 2026.xlsx"
      is de kolom aanwezig.
- [x] ppt_builder.R: build_report, save_report, build_all_reports (replaces create_report/create_reports)
- [x] Wire report building: template from config (bestandsnaam_template), output from bestandsnaam_rapportage
- [ ] Respect weergave settings: limiet_y_as, grafiek_richting, legenda_positie
- [ ] Handle NA/missing: show n.v.t. or blank (deels afgedekt: onderdrukte cellen tonen nu
      een lege plek in de grafiek; ook als een hele grafiek onder de drempel valt toont de
      grafiek nu assen met lege plekken i.p.v. niets; n.v.t./blank voor andere typen nog open)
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
  - [x] build_all_reports() called
  - [x] For each rapportage:
    - a. Load template from config (bestandsnaam_template)
    - b. For each slide row: prepare_report -> build_report (get_placeholder_data -> generate_content -> ph_with)
    - c. Save to output/ with bestandsnaam_rapportage (save_report via print(target=))
- [x] Progress reporting (cli::cli_progress_step per phase; cli_progress_bar during
      build_all_reports; summary block with success/failure counts and total duration)
- [x] Error isolation: one bad report doesn't kill the batch
      (`build_all_reports` in ppt_builder.R wraps each report in tryCatch and warns
      via cli::cli_alert_warning instead of aborting)

## Phase 6: Testing

- [x] Error-case tests: `test/error_cases.R` met verwachte foutentabellen voor
      `test/fouten/config.xlsx` (configuratiefouten) en `test/fouten/data.xlsx`
      (ontbrekende variabele in datafile)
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

- [x] ~~`ggplot2` in REQUIRED_PACKAGES but unused (charts are mschart)~~ Verwijderd uit
      REQUIRED_PACKAGES.
- [x] ~~`create_reports` in constants.R disagreed with the ppt_builder.R version and called a
      `create_report` signature that no longer existed~~
      Fixed; the dead copy in `constants.R` has been removed.
- [x] ~~`create_report` hardcoded template path and output filename (`my_presentation.pptx`)~~
      Fixed; report building reads `bestandsnaam_template` and `bestandsnaam_rapportage` from the config.
- [x] ~~`main.R` runs pipeline twice (test configs)~~ Moved to `test/error_cases.R`; `main.R` runs the pipeline once.
- [x] ~~`get_slide_config` in helpers.R takes `config` + `report_config` but `create_report`
      passes `slide_config` directly — redundant indirection~~
      Replaced by `get_slide_config_by_tab(config, tabblad_id)`; `get_weergave`,
      `get_slide_names`, and `get_content_data` removed.
- [ ] No unit tests; test/ only has error-case xlsx configs
- [x] ~~`tibble` en `writexl` ontbraken in REQUIRED_PACKAGES terwijl ze via `::` gebruikt
      worden~~ (config.R, data.R, execute.R). Toegevoegd aan REQUIRED_PACKAGES.
- [x] ~~Stray `??mschart::mschart_theme` token aan het einde van layout.R~~ Verwijderd.
- [x] Oude test-artefacten opgeruimd: `data/data.sav`, `data/data2.sav` en
      `data/percentages.xlsx` verwijderd; `output/` en Excel lock bestanden (`~$*`)
      toegevoegd aan `.gitignore` en uit git gehaald; dode functies verwijderd
      (`get_content_data`, `get_placeholder_weergave`, `validate_all_present`);
      `fake_data.R` beperkt tot de oko2026-sectie; `general testing.R` verwijderd.
- [x] `error_cases.R` herschreven: valideert `test/fouten/config.xlsx` en
      `test/fouten/data.xlsx` tegen verwachte foutentabellen ( GESLAAGD/GEFAALD
      per case i.p.v. handmatig console-readen). Bouwt geen rapportages.
- [x] ~~`type`-waarden in de config zijn `slide`, `text` en `barchart`, maar `generate_content()`
      switcht op `staafgrafiek`, `datum` en `inhoudsopgave`~~ Niet van toepassing op de actuele
      config: `type` gebruikt `staafgrafiek`, `inhoudsopgave` en `slide`; `slide`-rijen worden
      overgeslagen in `build_report()` (ppt_builder.R) voordat `generate_content()` draait.
- [x] ~~`build_ms_barchart` gaf `max()`-waarschuwingen wanneer alle cellen van een
      categorie onderdrukt zijn~~ Opgelost: een volledig onderdrukte categorie krijgt
      `-Inf` als sorteersleutel (`all(is.na(pct))`-check in content_generators.R), dus
      geen waarschuwing en een deterministische plek in de volgorde.
- [ ] `build_ms_barchart` hardcodes `pct` column and `0%` format — won't work for non-percentage charts
