## Summary
Status: passed
Passed: 9
Failed: 0
Decisions needed:
- None
Commit: 287753bacd4c178117b7a5c50d09f2cc474bf755

## Changes

- `scripts/check.sh` (new): Bash 3.2 and Ubuntu-compatible verification harness writing exclusively under `.build/`. Reads package `name` and `version` from `typst.toml`, stages `modernpro-coverletter.typ`, `typst.toml`, and `template/` under `.build/pkg/preview/<name>/<version>/`, and compiles all 9 targets (`example-coverletter`, `example-statement`, `template-coverletter`, `template-statement`, `header-overflow`, `header-overflow-centered`, `header-overflow-statement`, `two-page-letter`, `stress-statement`) to `.build/pdf/`. Fails on any Typst error or warning unless `--ci` is passed, which tolerates only `warning: unknown font family:` lines. Supports `--png DIR` (150 ppi `DIR/<doc>-<page>.png`) and `--diff REF` (`git archive` export into `.build/ref/`, ImageMagick `magick compare -metric AE` diff images into `.build/diff/`, reporting changed/added/removed/unchanged pages without modifying tracked files).
- `tests/two-page-letter.typ` (new): Fictional two-page cover letter fixture using the 1.0.3 API with centred header, justified text, long wrapped subject, and two enclosures.
- `tests/stress-statement.typ` (new): Fictional two-page research statement fixture using the 1.0.3 API with title, H1/H2 headings, bullet and numbered lists, citations, and bibliography.
- `tests/refs.bib` (new): Fictional BibTeX bibliography referenced by `tests/stress-statement.typ`.
- `.gitignore` (modified): Added `.build/`.
- `typst.toml` (modified): Extended `exclude` to `[ "/screenshots/", "/tests/", "/scripts/",]`.
- `.github/workflows/release.yml` (modified): Kept the version check in the validate step and replaced individual `typst compile` lines with `bash scripts/check.sh --ci`.

## Verification

Tooling: `typst 0.15.1 (9dfd3a08)`, `ImageMagick 7.1.2-32`, `/bin/bash` (GNU bash 3.2.57), `/opt/homebrew/bin/bash` (GNU bash 5.3.20).

| # | Check | Result | Details |
| --- | --- | --- | --- |
| 1 | `bash scripts/check.sh` | PASS | Exit 0; 9/9 targets compiled to `.build/pdf/` with zero warnings. |
| 2 | `bash scripts/check.sh --ci` | PASS | Exit 0; 9/9 targets compiled cleanly. |
| 3 | `bash scripts/check.sh --png .build/png` | PASS | Exit 0; rendered 11 PNG pages at 150 ppi to `.build/png/`. |
| 4 | `bash scripts/check.sh --diff main` | PASS | Exit 0; `Diff vs main: 0 changed, 4 added, 0 removed, 7 unchanged` (`stress-statement-1.png`, `stress-statement-2.png`, `two-page-letter-1.png`, `two-page-letter-2.png` added). |
| 5 | `/bin/bash scripts/check.sh --diff main` (macOS bash 3.2.57) | PASS | Exit 0; `Diff vs main: 0 changed, 4 added, 0 removed, 7 unchanged`. |
| 6 | `TYPST_IGNORE_SYSTEM_FONTS=true bash scripts/check.sh` | PASS | Exit 1 as expected; rejected `warning: unknown font family: pt serif` on all 9 targets. |
| 7 | `TYPST_IGNORE_SYSTEM_FONTS=true bash scripts/check.sh --ci` | PASS | Exit 0 as expected; tolerated `warning: unknown font family: pt serif` across all 9 targets. |
| 8 | `--ci` rejects non-font warnings (temporary `#block[#label("probe-warning")]` appended to `tests/two-page-letter.typ`, then reverted by hand) | PASS | `TYPST_IGNORE_SYSTEM_FONTS=true bash scripts/check.sh --ci` exited 1 with `FAIL [two-page-letter (pdf)]: disallowed warnings in --ci mode: tests/two-page-letter.typ:104:8: warning: label <probe-warning> is not attached to anything`, while tolerating unknown-font warnings on the other 8 targets. |
| 9 | `--diff main` catches a real difference (temporary one-line edit in `tests/header-overflow.typ` line 54: `Body begins here.` -> `Body begins here (temporary diff probe).`, then reverted by hand) | PASS | Reported `CHANGED header-overflow-1.png (AE=625.159)`, `CHANGED header-overflow-centered-1.png (AE=625.135)`, `CHANGED header-overflow-statement-1.png (AE=625.08)` (`Diff vs main: 3 changed, 4 added, 0 removed, 4 unchanged`) and wrote diff images under `.build/diff/`. Reverted by hand and re-verified `0 changed`. |

Passed: 9, Failed: 0.

## Screenshots

Rendered PNGs inspected at 150 ppi (gitignored under `.build/png/`):
- `.build/png/two-page-letter-1.png`
- `.build/png/two-page-letter-2.png`
- `.build/png/stress-statement-1.png`
- `.build/png/stress-statement-2.png`

## Regressions fixed / pre-existing issues

- Caught and fixed two shell exit-status bugs in `scripts/check.sh` during negative testing:
  1. `if ! typst compile ...; then status=$?; fi` masked the non-zero exit code behind `!`; replaced with `if typst compile ...; then status=0; else status=$?; fi`.
  2. `compile_target` relied on `set -e` inside an `||`-guarded call; added explicit `|| return 1` on `run_typst` calls so failures reliably fail the suite.
- Fixed journal title emphasis in `tests/two-page-letter.typ` (`*...*` -> `_..._`) after inspecting `.build/png/two-page-letter-2.png`.
- No regressions on `main` documents (`0 changed`, `7 unchanged`).

## Decisions needed

- None

## Commit hash

`287753bacd4c178117b7a5c50d09f2cc474bf755`
