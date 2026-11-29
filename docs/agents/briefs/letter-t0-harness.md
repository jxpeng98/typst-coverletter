# Handoff brief: letter-t0-harness

Task: letter-t0-harness
Strategy: single
max_iterations: 3

## Goal

Build the verification harness described in docs/agents/PLAN.md §S7. Every later task uses it to compile, render and diff the whole package against `main`. The rendered output of existing documents must not change.

## Scope

**Allowed paths**
- scripts/**
- tests/**
- .gitignore
- typst.toml (only its `exclude` list)
- .github/workflows/release.yml
- docs/agents/records/**

**Forbidden paths**
- modernpro-coverletter.typ, template/**, example-*.typ
- README.md, CHANGELOG.md
- screenshots/**, thumbnail.png, *.pdf
- update.py, release.sh, publishUpdate.sh, localUpdate.sh
- docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D6 and §S7 as written.
- Tests use only the current 1.0.3 API; later tasks extend them.
- Create:
  - tests/two-page-letter.typ
  - tests/stress-statement.typ
  - a fictional tests/refs.bib
- Keep tests/header-overflow.typ and its CI variants.

## Constraints

- Use Typst 0.15.1. There is no network.
- The 1.0.3 starter import is not in the local package cache. Compile the starters only through the §S7 local package path recipe.
- `scripts/check.sh`:
  - runs from the repository root, on macOS bash 3.2 and on ubuntu-latest
  - writes only under `.build/`
  - reads the package name and version from typst.toml
- Typst warns about every unknown font family, even when it sits inside a fallback list.
- Keep the diff small, with no commented-out code.

## Acceptance criteria

- PLAN.md A1, A5 and A6.
- `bash scripts/check.sh --diff main` reports zero changed pages for documents that exist on `main`. The new test documents are reported as added.
- The record demonstrates that `--diff` catches a real difference, using a temporary one-line edit to a test document that you then revert by hand.
- The record shows that `--ci` tolerates only unknown-font warnings.
- The CI validate step runs `bash scripts/check.sh --ci` after the version check.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record at the relay Record path, in the RECORD.md format.
- One commit on `optimize/2026-11`, with the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question, stop that item, continue the rest and list the question in the record. Stop at the iteration limit and record the remaining work.

## User approvals
