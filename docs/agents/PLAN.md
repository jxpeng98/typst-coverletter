# Project plan — modernpro-coverletter 1.1.0

## Goal

Polish the cover letter and statement details and usability within the existing design, and keep the CV/letter suite identical in tokens and masthead. Work happens on the local branch `optimize/2026-11` (base `main` @ e93ca65). Typst 0.15.1 is the reference compiler. Agents never push, tag or publish.

## Audit findings

| ID | Finding | Where (base commit) |
| --- | --- | --- |
| L1 | Statement: the gap below the title is larger than the gap between sections because `doc-title-content-gap` (1.1em) and the first H1's `heading-1-before` (1.45em) stack; the #dde3ea rule under the title is nearly invisible and repeats the masthead rule | `statement()` 806-823, H1 show rule 784-792 |
| L2 | Statement H1 is 11pt beside a 10.8pt body, so the hierarchy is barely visible | `default-letter-style.heading-1-size` |
| L3 | Letters default to `repeat-header: false`: page 2 of a two-page letter has no header and no page number | `resolve-letter-config` 172 |
| L4 | No signature image support | `render-closing` 529-556 |
| L5 | The recipient block uses the body leading (0.85em at 9.8pt), which reads loose for an address block | `recipient-block` 489 |
| L6 | No PDF metadata (empty PDF title/author) | `coverletter()`, `statement()` |
| L7 | Paper size fixed to Typst's default A4; no documented US Letter option | `set page` in both entry points |

## Decisions

- D1 Keep the current design (tokens, masthead, header styles, rhythm presets). No new themes.
- D2 Shared contract below (identical in the modernpro-cv plan).
- D3 Non-breaking API: 1.0.x flat and grouped arguments keep working and explicit user values beat new defaults; an explicit `layout.repeat-header: false` keeps today's letter behaviour. Version 1.1.0.
- D4 No new package dependencies; no network upgrades.
- D5 `update.py` may be run but not edited; never touch `release.sh`, `publishUpdate.sh`, `localUpdate.sh`.
- D6 Sample content stays fictional.

## Shared contract (CV ⇄ letter)

- Tokens: ink #1f2933, muted #667085, accent #1e3a5f, rule #dde3ea; font ("PT Serif", "Libertinus Serif"); margins left/right 2.2cm, top 2cm; masthead geometry and header modes unchanged at default settings.
- `layout.paper`: any Typst paper name, default "a4"; the masthead keeps the same distance from the top-left corner.
- PDF metadata via `set document` from the plain text of `profile.name`: CV title "<Name> — Curriculum vitae", letter "<Name> — Cover letter", statement "<Name> — <statement title>"; author "<Name>". Users can still override with their own `set document`.
- Default date format "[day] [month repr:long] [year]".
- Page counter "n / N" only when the document has N > 1 pages.
- The duplicated masthead/contact code is not refactored in this round.

## Design specification

### S1 Statement title block (L1, L2)

- Remove the rule under the statement title; the masthead rule already separates. `doc-title-rule-gap` / `statement-title-rule-gap` stay accepted but become no-ops.
- When the body starts with a level-1 heading, the visible title-to-heading gap equals the larger of `doc-title-content-gap` and `heading-1-before`, never their sum (collapsing/weak spacing). Gaps elsewhere are unchanged.
- H1: 12pt bold in the accent colour (#1e3a5f), sentence case, no rule — the CV's section colour without its uppercase treatment. `heading-1-size` default becomes 12pt (override still works). H2 unchanged (10.8pt italic ink).

### S2 Continuation header default (L3)

- `coverletter` defaults to `repeat-header: true`, like `statement`: pages ≥ 2 show "Name · Cover letter · 2 / 2". Page 1 renders exactly as before; an explicit false is honoured.

### S3 Signature (L4)

- New `closing.signature` (content, typically `image("sig.png", height: 1.1cm)`), rendered left-aligned between the salutation and the typed name using the existing `signature-spacing`. Without it, the closing renders exactly as before.

### S4 Recipient block (L5)

- New rhythm token `recipient-line-spacing` (compact 0.45em, default 0.55em, relaxed 0.7em), overridable via `layout.recipient-line-spacing`, used for the recipient lines and the date. The gap to the subject is unchanged.

### S5 Metadata and paper (L6, L7)

- Per the shared contract, for both `coverletter` and `statement`.

### S6 Documentation and release

- README: new defaults and options, signature recipe, US Letter recipe, statement heading changes. CHANGELOG `## [1.1.0] - <date>`.
- Regenerate screenshots/coverletter.png and statement.png (1240×1754, 150 ppi), thumbnail.png (1844×2608) from the same documents/pages as now, and the tracked example-statement.pdf.
- `python3 update.py 1.1.0`; then add `compiler = "0.15.0"` to `[package]` in typst.toml.

### S7 Verification harness

- `scripts/check.sh` (bash; needs only typst, plus ImageMagick `magick` for `--diff`) compiles to `.build/pdf/`: example-coverletter.typ, example-statement.typ, tests/header-overflow.typ (the two variants CI uses today, plus `--input kind=statement`), template/coverletter.typ and template/statement.typ, and the new tests. Template starters compile against the working tree by copying modernpro-coverletter.typ, typst.toml and template/ to `.build/pkg/preview/modernpro-coverletter/<version>/` and passing `--package-path .build/pkg` (the 1.0.3 starter import is not in the local package cache).
- Fails on any error; fails on any warning unless `--ci`, which tolerates only `unknown font family` warnings.
- `--png DIR` also renders every page to `DIR/<doc>-<page>.png` at 150 ppi. `--diff REF` renders REF (exported with `git archive` into `.build/ref/`) and the working tree, compares pages with `magick compare -metric AE`, writes diff images to `.build/diff/`, prints changed/added/removed pages, and never touches tracked files.
- New tests (fictional data, tracked files only): `tests/two-page-letter.typ` (centred header, justified text, long subject, two enclosures, enough text for two pages); `tests/stress-statement.typ` (title, H1/H2, list, citations and bibliography from a new `tests/refs.bib`); in t1, `tests/signature.typ` with `tests/assets/signature.svg` (a simple fictional scribble) and a `--input paper=us-letter` variant of the two-page letter.
- `.build/` added to .gitignore; `/tests/` and `/scripts/` added to the typst.toml `exclude`. CI validate step keeps the version check and replaces the individual compile lines with `bash scripts/check.sh --ci`.

## Tasks

| ID | Owner | Strategy | Status |
| --- | --- | --- | --- |
| letter-t0-harness | antigravity | single | accepted |
| letter-t1-polish | antigravity | single | accepted |
| letter-t2-release-docs | antigravity | single | accepted |

Spec coverage: t0 S7; t1 S1–S5 (code and tests); t2 S6 (all documentation). Tasks run in order, each starting from the previous task's commit.

## Acceptance criteria

- A1 `bash scripts/check.sh` passes with zero warnings and `bash scripts/check.sh --ci` passes.
- A2 `bash scripts/check.sh --diff main` changes only pages the task intends; the record lists them with before/after PNGs under `.build/screens/<task>/`.
- A3 All 1.0.x documents compile; with default settings, the first page of every letter and statement keeps its masthead pixel-identical to `main`.
- A4 Every spec item of the task is met and visible in screenshots; L1–L7 are resolved by the end of t2.
- A5 Diff hygiene: only allowed paths changed; no duplicated rules, dead code or commented-out code; no new dependencies.
- A6 One commit per task on `optimize/2026-11` with trailers `Agent: antigravity` and `Task: <id>`.

## Handoff log

Record the task, run ID, record path and accept or reject decision.
When accepting, add `- Accepted commit: <full git commit hash>` on its own line.

- 2026-11-29 planned: letter-t0-harness → letter-t1-polish → letter-t2-release-docs, queued for Antigravity (single, each task `--after` the previous one, base a fresh branch commit). Records: docs/agents/records/<task>-antigravity.md. Accept gate pending.

### Acceptance on 2026-11-29

The original harness run stopped during Antigravity toolbox construction. Both failed session databases identify the Qiongli orchestration tool. Its parameter schema contains a control-character range written with Unicode escapes that the Antigravity regex validator rejected. The retry used the original briefs and Antigravity’s native sandbox in a clean local clone, with the unrelated plugin temporarily disabled. Each task started after its predecessor produced its commit and record.

- letter-t0-harness accepted with the final checks below. Run `da040b2cd20b48c6a16ea758e95ff1ef`, [agent record](records/letter-t0-harness-antigravity.md).
- Accepted commit: 287753bacd4c178117b7a5c50d09f2cc474bf755
- letter-t1-polish accepted with the final checks below. Run `f937f90673d04c418d91da7111649309`, [agent record](records/letter-t1-polish-antigravity.md).
- Accepted commit: d831f59afa50011592ec2abb9e61340b271478f7
- letter-t2-release-docs accepted with the final checks below. Run `7a76822a01b94bcebd26db10f48632d1`, [agent record](records/letter-t2-release-docs-antigravity.md).
- Accepted commit: 353f09505a0de581cf4243d2c7d3b7dd8974e578

- Review correction for styled names, independently overridden metadata fields and inherited paper sizes.
- Accepted commit: 45e368653931fd0c6c95e7e339159f271399bff4

| Specification | Observed result |
| --- | --- |
| S1 | The statement title has no second rule. The PDF positions for title/H1 spacing inputs of (20,0), (0,20), (12,20) and (20,12) pt coincide. All four add 20 pt relative to (0,0). The H1 uses the accent and defaults to 12 pt. |
| S2 | Two-page letters and statements display 2/2 on the second page by default. Supplying false removes the continuation counter in both. The top 250 pixels of all seven baseline first pages match main exactly. |
| S3 | The SVG signature appears between the salutation and the typed name. A separate two-page test confirms the closing order. |
| S4 | The signature fixture checks the compact, default and relaxed recipient spacing values and an explicit override. The address, subject and greeting render in the expected order. |
| S5 | Both entry points inherit US Letter and honour an explicit A5. Styled names and statement titles survive PDF export. Manual title and author set independently or together win over automatic values. |
| S6 | Package and starter versions are 1.1.0, with compiler 0.15.0. Both tracked screenshots and the thumbnail match the final source renders exactly. The tracked statement PDF matches the rebuilt page at 100 ppi and contains the expected title and author. |
| S7 | All 13 targets pass with Typst 0.15.1 in strict and CI modes. CI also passes with system fonts disabled. Injected compilation errors fail, unknown-font warnings fail in strict mode and pass in CI, and convergence warnings fail in CI. |

The final diff against main shows 6 changed, 9 added, 0 removed and 1 unchanged page. The two header-overflow cases change by about one antialiased pixel or less outside the masthead. The other differences come from the planned address and statement treatment. The t0 baseline diff had 0 changed and 7 unchanged pages. All three original task commits have the required trailers.
