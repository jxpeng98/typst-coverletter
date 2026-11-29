## Summary
Status: passed
Passed: 8
Failed: 0
Decisions needed:
- None
Commit: 353f09505a0de581cf4243d2c7d3b7dd8974e578

## Changes

- `typst.toml` (modified): Bumped `version = "1.1.0"` via `python3 update.py 1.1.0` and added `compiler = "0.15.0"` under `[package]`.
- `modernpro-coverletter.typ` (modified): Version/date header block updated to `1.1.0` / `2026-11-29` by `python3 update.py 1.1.0` (no code changes needed).
- `template/coverletter.typ`, `template/statement.typ` (modified): Package imports updated to `@preview/modernpro-coverletter:1.1.0` by `python3 update.py 1.1.0`.
- `README.md` (modified): Updated version references to `1.1.0` via `update.py`, kept existing structure, and documented all 1.1.0 defaults and options:
  - Continuation header default (`repeat-header: true`) for both cover letters and statements, with `repeat-header: false` recipe
  - Statement title rule removal, collapsed leading H1 gap, and `12pt` bold accent H1 styling
  - `closing.signature` recipe (`image("signature.svg", height: 1.1cm)`)
  - `layout.recipient-line-spacing` option, rhythm defaults (`0.45em` / `0.55em` / `0.7em`), and recipe
  - `layout.paper` option and US Letter recipe
  - Automatic PDF title/author metadata (`set document`) and override guidance
  - Legacy no-op note for `doc-title-rule-gap` / `statement-title-rule-gap` and local `bash scripts/check.sh` command
- `CHANGELOG.md` (modified): Added `## [1.1.0] - 2026-11-29` covering all Added, Changed, and Documentation updates.
- `screenshots/coverletter.png` (`1240x1754` at 150 ppi), `screenshots/statement.png` (`1240x1754` at 150 ppi), `thumbnail.png` (`1844x2608` at 223 ppi), and `example-statement.pdf` (regenerated): Rebuilt from final 1.1.0 code with Typst 0.15.1.

## Verification

Tooling: `typst 0.15.1 (9dfd3a08)`, `ImageMagick 7.1.2-32`.

| # | Check | Result | Details |
| --- | --- | --- | --- |
| 1 | `bash scripts/check.sh` | PASS | Exit 0; staged `.build/pkg/preview/modernpro-coverletter/1.1.0/` and compiled all 11 targets to `.build/pdf/` with zero warnings. |
| 2 | `bash scripts/check.sh --ci` | PASS | Exit 0; 11/11 targets compiled cleanly. |
| 3 | `bash scripts/check.sh --png .build/png` | PASS | Exit 0; rendered 14 PNG pages at 150 ppi. |
| 4 | `bash scripts/check.sh --diff main` | PASS | Exit 0; `Diff vs main: 6 changed, 7 added, 0 removed, 1 unchanged` (1.1.0 working tree vs 1.0.3 `main`; starters compiled against their respective versions via local package staging). |
| 5 | README Typst code block compilation | PASS | All 16/16 `typst` blocks extracted from `README.md` compiled cleanly against staged `@preview/modernpro-coverletter:1.1.0` with zero errors and zero warnings. |
| 6 | Regenerated screenshot & thumbnail dimensions | PASS | `screenshots/coverletter.png` `1240x1754`, `screenshots/statement.png` `1240x1754`, `thumbnail.png` `1844x2608`. |
| 7 | Regenerated `example-statement.pdf` metadata | PASS | XMP `dc:title = 'Dr. Nova Placeholder — Fictional Research Statement'`, `dc:creator = 'Dr. Nova Placeholder'`. |
| 8 | Release workflow `CHANGELOG.md` extractor for `1.1.0` | PASS | `awk` release-notes extractor matched `## [1.1.0] - 2026-11-29` and extracted non-empty notes cleanly. |

Passed: 8, Failed: 0.

## Screenshots

Before/after PNGs of every regenerated image saved and visually inspected under `.build/screens/letter-t2-release-docs/`:
- `screenshots/coverletter.png`:
  - `.build/screens/letter-t2-release-docs/coverletter-before.png`
  - `.build/screens/letter-t2-release-docs/coverletter-after.png`
- `screenshots/statement.png`:
  - `.build/screens/letter-t2-release-docs/statement-before.png`
  - `.build/screens/letter-t2-release-docs/statement-after.png`
- `thumbnail.png`:
  - `.build/screens/letter-t2-release-docs/thumbnail-before.png`
  - `.build/screens/letter-t2-release-docs/thumbnail-after.png`

## Regressions fixed / pre-existing issues

- None; no template or example defects were found while documenting and verifying 1.1.0.

## Decisions needed

- None

## Commit hash

`353f09505a0de581cf4243d2c7d3b7dd8974e578`
