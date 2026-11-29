# Handoff brief: letter-t1-polish

Task: letter-t1-polish
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S1–§S5, which resolves findings L1–L7:
- a cleaner statement title block and a stronger H1
- the continuation header on by default for letters
- `closing.signature`
- a tighter recipient block
- PDF metadata
- `layout.paper`

## Scope

**Allowed paths**
- modernpro-coverletter.typ
- tests/** (including tests/assets/signature.svg)
- scripts/check.sh (only to add document variants)
- docs/agents/records/**

**Forbidden paths**
- template/**, example-*.typ
- README.md, CHANGELOG.md, typst.toml
- screenshots/**, thumbnail.png, *.pdf
- .github/**
- update.py, release.sh, publishUpdate.sh, localUpdate.sh
- docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D6 and the shared contract.
- New options:
  - `closing.signature`
  - `layout.recipient-line-spacing`, plus the matching rhythm token
  - `layout.paper`
- An explicit `layout.repeat-header: false` keeps the old letter behaviour.
- H1 is 12pt bold, in the accent colour.

## Constraints

**Typst scoping**
- The page, text and par rules must stay in the template function bodies. A source comment explains why.
- Set rules inside `if {}` blocks and helpers are scoped to that block.

**Visual scope**
- The masthead on page 1 stays pixel-identical to `main`.
- Gaps other than those §S1 and §S4 name stay unchanged.

**Visual review**
- Inspect your renders yourself.
- Save before/after PNGs of these pages to `.build/screens/letter-t1-polish/`:
  - the statement first page
  - page 2 of the two-page letter
  - the signature closing
  - the recipient block
  - the us-letter first page
- No commented-out code.

## Acceptance criteria

PLAN.md A1–A6, plus:
- In the statement title block:
  - there is no rule under the title
  - the gap from the title to the first H1 equals the larger of the two tokens
  - H1 is clearly stronger than the body
- Page 2 of a letter shows "Name · Cover letter · 2 / 2", while single-page letters are unchanged.
- The signature image sits between the salutation and the name.
- The recipient lines are tighter.
- The PDF title and author are set.
- US Letter keeps the masthead position.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record, at the Record path the relay gives, in the RECORD.md format, with the screenshot paths.
- One commit on `optimize/2026-11`, carrying the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question, stop that item, continue the rest and list the question in the record. Stop at the iteration limit and record the remaining work.

## User approvals
