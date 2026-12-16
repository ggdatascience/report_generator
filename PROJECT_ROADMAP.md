# Project Roadmap

Leest een Excel-configuratie met rapporten, slides, databronnen en weergave-instellingen.
Berekent gewogen en ongewogen aantallen en percentages per slide op basis van .sav-data.
Rendert de resultaten in .pptx-rapporten met tekst en mschart-grafieken via officer.

## Afronding (af)

- **Fase 1 – Codebase geconsolideerd:** dode code verwijderd, naamswijzigingen doorgevoerd
  (`REQUIRED_TABLES`, `tabblad_id`), compute/data/io/config-bugs gefixt, entry point
  `run_report_pipeline(config_path)` in execute.R.
- **Fase 1.5 – Multi-value cel-splitsing:** slide-configs kunnen `;`-gescheiden waarden bevatten
  in `variabele`, `waarde`, `data_id`, `gebiedsniveau_id` en `tijd_waarde`; lengte-afwijkingen
  en fout-edges worden gemeld via de validatie-tibellen. Zie README "Meerdere waarden per regel".
- **Fase 2 (deels) – Validatie:** required columns per sheet, enum-checks
  (`ENUM_SLIDE_CONFIG`/`ENUM_WEERGAVE`) en foutenverzameling via `assert_valid()` geïmplementeerd.
- **Fase 3 – Computation engine:** `create_computation_plan()`, `compute_all_counts()` (incl.
  tijd_waarde-, gebiedsniveau- en uitsplitsings-logica, labels uit labelled doubles met
  config-overlay), `compute_all_percentages()` met `show_pct`-onderdrukking. `tijd_waarde`
  wordt als kolom meegenomen in de resultatentabel (NA wanneer geen jaar is ingesteld).
- **Fase 4 (deels) – Template rendering:** mschart als chart-engine, `generate_content()`-dispatch,
  `build_ms_barchart` met configureerbare tick labels en sortering (`grafiek_sortering`),
  `build_all_reports()` in ppt_builder.R.
- **Fase 5 – Pipeline:** `run_report_pipeline()` volledig gewired met
  `cli`-voortgangsrapportage en error-isolation per rapportage.
- **Fase 6 (deels) – Error-case tests:** `test/error_cases.R` valideert `test/fouten/config.xlsx`
  en `test/fouten/data.xlsx` tegen verwachte foutentabellen.
- **Opruiging:** dode functies en test-artefacten verwijderd, `.gitignore` aangepast,
  `REQUIRED_PACKAGES` bijgewerkt (ggplot2 verwijderd, tibble/writexl/cli toegevoegd),
  `main.R` draait de pipeline één keer.

## Fase 2: Config-schema en validatie (rest)

- [ ] Type-enforcement van alle kolommen op één plek als validatie: expliciet schema per
      tabblad/kolom (naast REQUIRED_TABLES), centralized coercie in load_config()/validatiefase.
      Voorkomt readxl-type-inferentie-fallen (volledig lege kolom -> logisch NA, zoals bij
      grafiek_sortering) en maakt ad-hoc coercies in helpers.R/config.R overbodig; omvat de
      hieronder staande enum-checks.
- [ ] Cross-referentie-validatie:
  - rapportages.tabblad_id -> bestaat als sheet (nu afgehandeld in unnest_slide_configs: abort)
  - slides.data_id -> bestaat in data-sheet
  - slides.(data_id, gebiedsniveau_id) -> bestaat in distinct(gebiedsniveaus) (anti_join)
  - slides.tijd_waarde -> niet-NA voor berekeningsrijen (validate_slide_configs() in config.R;
    anders wordt er niet op jaar gefilterd in compute_all_counts())
  - weergave.(tabblad_id, slide_id, placeholder_id) -> komt voor in slide_configs
- [ ] Uniqueness: rapportage_id, data_id, (slide_id, placeholder_id) per tabblad
- [ ] Reference config/config.xlsx dat de validatie doorstaat

## Fase 3: Computation engine (rest)

## Fase 4: Template rendering (rest)

- [ ] Controleren/afmaken: weergave-instellingen limiet_y_as, grafiek_richting, legenda_positie
      worden gerespecteerd in de grafiek-opmaak
- [ ] NA/missing afwerken: n.v.t./blank voor contenttypes anders dan staafgrafiek
      (onderdrukte cellen tonen al een lege plek in de grafiek)
- [ ] `inhoudsopgave` implementeren: `generate_content()` levert nu alleen de tekst uit
      `omschrijving`; de inhoudsopgave zelf (verwijzingen naar slide-nummers) wordt nog niet gebouwd
- [ ] Testen met een minimaal template van 2 slides
- [ ] Beslissen: `build_ms_barchart` hardcoded `pct`-kolom en `0%`-format — limitation accepteren
      of generieker maken voor niet-percentage-grafieken

## Fase 6: Tests (rest)

- [ ] Unit tests: compute (count, percentage, weighted, unweighted, uitsplitsing)
- [ ] Unit tests: validation (missing columns, bad enums, broken cross-refs)
- [ ] Integration: kleine .sav + 1-slide template -> verify output .pptx
- [ ] Edge cases: empty data, all-NA, weight = 0, single-level factor

## Fase 7: Documentatie en polish

- [x] README: install-stap (Voorbereiding), testrun met de bijgeleverde fake data als
      stap in het stappenplan, kolomreferentie, instellingen en themakleuren gedocumenteerd
- [x] Roxygen-docs (Nederlands) toegevoegd aan alle functies in R/: beschrijvende
      titel, beschrijving, @param/@return, `@keywords internal`. Convention: internal
      i.p.v. @export (geen broncode-pakket; main.R sourcet R/ in de global environment).
      constants.R bevat alleen constanten (geen roxygen nodig); dubbele # comments
      die met de roxygen-blokken overlapten zijn opgeruimd.
- [ ] Werkend end-to-end voorbeeld met fake data (deels gedekt: testrun in stappenplan
      draait de pipeline op data/oko2026.sav)
- [x] Foutmeldingen consequent Nederlands maken: bestaande fouten zijn Nederlands;
      in check.R is de foutmelding herformuliert ("Bestand niet gevonden: <path>").
      Nieuwe functies gebruiken door consistent Nederlands ("Bestaat niet", "ontbreekt")
- [ ] DESCRIPTION-file indien installeerbaar package
- [ ] data/fake_data.R verplaatsen naar inst/testdata/ of verwijderen

## Fase 8: Performance (afwachten tot nodig)

- [ ] Data vooraf filteren op tijd_waarde + gebiedsniveau één keer per rapportage
- [ ] Paralleliseren over rapportages bij N > 50
- [ ] Profilen met echte data om aanvaardbare runtime te bevestigen

## Known Issues

- [ ] Geen unit tests; test/ bevat error_cases.R, test/fouten/ met error-case workbooks
      en test/test_build_ms_barchart.R (preview-script, geen asserts)
- [ ] `build_ms_barchart` hardcodes `pct`-kolom en `0%`-format (zie Fase 4-beslispunt)