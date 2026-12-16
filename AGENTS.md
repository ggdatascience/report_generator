# Project instructions for report_generator

The `R/` folder is sourced alphabetically into the global environment by `main.R`
(`list.files('R') |> walk(source)`). Ordering matters when adding files: a later
file silently shadows a same-named function from an earlier one.

## Language

Input from a file with Dutch columns keeps them in Dutch. Error messages and comments in Dutch.
Functions, function arguments, and defined objects/variables in English.

## Git

Commit messages are written in Dutch.

## Editing files

The `.xlsx` config files under `config/` and `test/` are edited by the user, not by
the assistant. Report anything seen in a config that looks like it needs editing,
and wait for an explicit instruction before changing any file.

## Dependencies

Always ask before adding a new R package. When a package in `REQUIRED_PACKAGES`
appears unused, notify the user and wait for their decision before editing
`R/constants.R`.

## Execution

Never execute `main.R` or `run_report_pipeline()`. Read and reason about the code
freely; the user runs the pipeline themselves. The user runs `main.R` from the
project root; error-case scripts live in `test/` (e.g. `test/error_cases.R`).

## Testing

No unit tests for now. Do not add testthat files unprompted.

## Roadmap

Keep `PROJECT_ROADMAP.md` in sync with behavior changes. Flag drift when found
rather than leaving it unchecked. `PROJECT_ROADMAP.md` is the single source of
truth for project state; `software_design_document.md` has been removed.