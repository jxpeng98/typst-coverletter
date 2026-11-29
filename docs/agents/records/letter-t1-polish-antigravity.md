## Summary
Status: passed
Passed: 9
Failed: 0
Decisions needed:
- None
Commit: d831f59afa50011592ec2abb9e61340b271478f7

## Changes

- `modernpro-coverletter.typ` (modified):
  - **S1 (L1, L2)**: Removed the rule under the statement title (keeping `doc-title-rule-gap` / `statement-title-rule-gap` accepted as no-ops). Switched `doc-title-content-gap` and `heading-1-before` to weak spacing (`v(..., weak: true)`) so a leading H1 collapses against the title to the larger of the two tokens while all other gaps stay unchanged. Updated `default-letter-style.heading-1-size` to `12pt` (overridable via `theme.heading-1-size`) and rendered H1 in `cfg.accent` (`#1e3a5f`), keeping H2 unchanged (`10.8pt` italic ink).
  - **S2 (L3)**: Changed `resolve-letter-config`'s `repeat-header` default from `false` to `true` (removing the now-redundant `statement-layout` wrapper in `statement()`). Multi-page letters now display `Name · Cover letter · n / N` from page 2 onward, single-page letters show no header or page counter, and explicit `layout.repeat-header: false` keeps the old letter behaviour.
  - **S3 (L4)**: Added `closing.signature`, rendered left-aligned between the salutation and typed name in `render-closing` using `signature-spacing`, with identical output when omitted.
  - **S4 (L5)**: Added `recipient-line-spacing` to `letter-rhythm` (compact `0.45em`, default `0.55em`, relaxed/spacious `0.7em`) and `layout.recipient-line-spacing`, applied in `recipient-block` while keeping `recipient-top-gap` and `recipient-subject-gap` unchanged.
  - **S5 (L6, L7)**: Added `_plain-text` / `_clean-plain-text` helpers and top-level `set document(title: ..., author: ...)` in both `coverletter()` (`<Name> — Cover letter`) and `statement()` (`<Name> — <statement title>`), allowing users to override via `#set document(...)`. Added `layout.paper` (default `"a4"`) passed to `set page(paper: cfg.paper, ...)` in both entry points while preserving masthead distance from the top-left corner.
- `tests/assets/signature.svg` (new): Fictional handwritten scribble SVG for signature closing tests.
- `tests/signature.typ` (new): Tests `closing.signature` rendering and asserts `resolve-letter-config` defaults and overrides (`repeat-header`, `paper`, `heading-1-size`, `recipient-line-spacing`).
- `tests/two-page-letter.typ` (modified): Added optional `--input paper=us-letter` (default `"a4"`).
- `scripts/check.sh` (modified): Registered `two-page-letter-us-letter` and `signature` targets.

## Verification

Tooling: `typst 0.15.1 (9dfd3a08)`, `ImageMagick 7.1.2-32`.

| # | Check | Result | Details |
| --- | --- | --- | --- |
| 1 | `bash scripts/check.sh` | PASS | Exit 0; 11/11 targets compiled to `.build/pdf/` with zero warnings. |
| 2 | `bash scripts/check.sh --ci` | PASS | Exit 0; 11/11 targets compiled cleanly. |
| 3 | `bash scripts/check.sh --png .build/png` | PASS | Exit 0; rendered 14 PNG pages at 150 ppi (A4 `1240x1754`, US Letter `1275x1650`). |
| 4 | `bash scripts/check.sh --diff main` | PASS | Exit 0; `Diff vs main: 6 changed, 7 added, 0 removed, 1 unchanged`. Changed pages on `main`: `example-coverletter-1.png` (S4 tighter recipient block; top diff Y=329px), `template-coverletter-1.png` (S4; top diff Y=329px), `example-statement-1.png` (S1 title rule removed, collapsed H1 gap, 12pt accent H1; top diff Y=308px), `template-statement-1.png` (S1; top diff Y=308px), `header-overflow-1.png` (AE=0.265686, max channel delta 1/255 on body line; masthead 0px changed, `body-start.y` bit-identical at `237.0649133858268pt`), `header-overflow-centered-1.png` (AE=1.06961, max channel delta 1/255 on body/closing; masthead 0px changed). `header-overflow-statement-1.png` unchanged (`0px`). Added: `signature-1.png`, `stress-statement-{1,2}.png`, `two-page-letter-{1,2}.png`, `two-page-letter-us-letter-{1,2}.png`. |
| 5 | Masthead pixel-identity check against `main` | PASS | Difference bounding boxes start at Y=308px (statements, at removed title rule) and Y=329px (letters, at recipient line 2) — page 1 mastheads (`Y=0..240px`) are 0px changed across all `main` documents. |
| 6 | PDF Title & Author metadata check across all 11 `.build/pdf/*.pdf` | PASS | All cover letters have `<Name> — Cover letter`, all statements have `<Name> — <statement title>` (fallback `Statement`), and author `<Name>` with metadata boxes cleanly stripped from `header-overflow`. |
| 7 | User `#set document(...)` override test | PASS | Verified user `#set document(title: ..., author: ...)` overrides template metadata on both `coverletter` and `statement`. |
| 8 | US Letter vs A4 masthead position | PASS | Verified `name` anchor sits at `(62.36pt, 75.86pt)` on both A4 (`595.28pt × 841.89pt`) and US Letter (`612pt × 792pt`). |
| 9 | Explicit `layout.repeat-header: false` on 2-page letter | PASS | Verified page 2 header region (`1240×110+0+0`) is pure white (`min=1.0`, no header or page number). |

Passed: 9, Failed: 0.

## Screenshots

Before/after PNGs captured and visually inspected under `.build/screens/letter-t1-polish/`:
- Statement first page:
  - `.build/screens/letter-t1-polish/example-statement-p1-before.png`
  - `.build/screens/letter-t1-polish/example-statement-p1-after.png`
  - `.build/screens/letter-t1-polish/stress-statement-p1-before.png`
  - `.build/screens/letter-t1-polish/stress-statement-p1-after.png`
- Page 2 of the two-page letter:
  - `.build/screens/letter-t1-polish/two-page-letter-p2-before.png`
  - `.build/screens/letter-t1-polish/two-page-letter-p2-after.png`
- Signature closing:
  - `.build/screens/letter-t1-polish/signature-closing-before.png`
  - `.build/screens/letter-t1-polish/signature-closing-after.png`
- Recipient block:
  - `.build/screens/letter-t1-polish/recipient-before.png`
  - `.build/screens/letter-t1-polish/recipient-after.png`
  - `.build/screens/letter-t1-polish/two-page-letter-p1-before.png`
  - `.build/screens/letter-t1-polish/two-page-letter-p1-after.png`
- US Letter first page:
  - `.build/screens/letter-t1-polish/us-letter-p1-before.png`
  - `.build/screens/letter-t1-polish/us-letter-p1-after.png`

## Regressions fixed / pre-existing issues

- Resolved audit findings L1–L7 from `docs/agents/PLAN.md`.
- Note on `header-overflow-1.png` (`AE=0.265686`) and `header-overflow-centered-1.png` (`AE=1.06961`): enabling `repeat-header: true` by default on `coverletter` adds an empty `context` page header on page 1 (matching `statement`), which leaves all layout coordinates bit-for-bit identical (`body-start.y = 237.0649133858268pt`) and mastheads 100% pixel-identical, while causing a 1/255 rasterizer antialiasing rounding delta on a few body-text edge pixels. Passing `layout: (repeat-header: false)` yields `AE=0`.

## Decisions needed

- None

## Commit hash

`d831f59afa50011592ec2abb9e61340b271478f7`
