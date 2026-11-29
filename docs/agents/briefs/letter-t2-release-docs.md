# Handoff brief: letter-t2-release-docs

Task: letter-t2-release-docs
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S6 to prepare modernpro-coverletter 1.1.0. This covers the README, the CHANGELOG, the version bump and the `compiler` field. It also regenerates the screenshots, the thumbnail and the tracked example-statement.pdf from the final code.

## Scope

- Allowed paths:
  - README.md
  - CHANGELOG.md
  - typst.toml (version via update.py, plus the `compiler` field)
  - modernpro-coverletter.typ (only the header block written by update.py, and minimal fixes for defects found while documenting; list each fix in the record)
  - template/** (version imports from update.py, and small clarity edits)
  - example-*.typ (only fixes the docs require; list each one)
  - screenshots/*.png, thumbnail.png, example-statement.pdf
  - tests/**
  - docs/agents/records/**
- Forbidden paths:
  - .github/**
  - release.sh, publishUpdate.sh, localUpdate.sh
  - update.py (editing it; running it is allowed)
  - docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D6 apply.
- Run `python3 update.py 1.1.0`, then add `compiler = "0.15.0"` under `[package]`.
- The README keeps its structure and adds:
  - the new defaults (continuation header, statement headings)
  - a `closing.signature` recipe
  - `layout.recipient-line-spacing`
  - `layout.paper` with a US Letter recipe

## Constraints

- Keep all content fictional.
- Screenshots use the same documents, pages and pixel sizes as now: 1240×1754 for screenshots and 1844×2608 for the thumbnail. Render them with typst PNG export.
- check.sh compiles the starters against the 1.1.0 working tree through the local package path.
- Inspect your renders yourself. Save before/after PNGs of every regenerated screenshot to `.build/screens/letter-t2-release-docs/`.

## Acceptance criteria

PLAN.md A1–A6 apply, plus:
- Every option added in t1 is documented.
- Every README code block compiles against 1.1.0.
- The CHANGELOG has a 1.1.0 entry.
- The version is 1.1.0 everywhere update.py touches, plus the `compiler` field.
- The screenshots, thumbnail and example-statement.pdf are regenerated from the final code.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record, at the Record path the relay gives, in the RECORD.md format, with the screenshot paths.
- One commit on `optimize/2026-11` carrying the relay trailers.
- Do not switch branches, push, tag or publish.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question, stop that item, continue the rest and list the question in the record. Stop at the iteration limit and record the remaining work.

## User approvals
