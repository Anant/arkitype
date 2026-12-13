# Arkitype Roadmap

Arkitype is a standard vocabulary and file layout for describing a system so that people and agents can build, run, and regenerate it. It originated in Rahul Singh's repository and now lives at Anant (`Anant/arkitype`).

This file is the repo-level roadmap. It groups open GitHub issues into **waves**. Each wave starts with planning: every issue in it gets an implementation-ready spec under [`docs/issues/`](docs/issues/README.md) before any build work begins.

> `.manage/ROADMAP.md` is a separate, older product requirements document (an AI learning platform PRD). It is not this roadmap and is left unchanged.

## How waves work

1. **Plan.** Write one spec per issue in `docs/issues/NNNN-<slug>.md` using the shape in [`docs/issues/README.md`](docs/issues/README.md). Specs are docs-only and land through a PR to `dev`.
2. **Build.** A session or person picks up one spec, works on a branch off `dev`, and opens a PR to `dev`. The spec's acceptance criteria are the review checklist.
3. **Release.** `dev` is promoted to `main` by a maintainer. Work sessions never push to or merge into `main`.

Branch rules for every wave: branch from `dev`, open PRs against `dev`, do not merge your own PR, do not touch `main`.

## Wave 1 — W1-ARK: workflows, opinions, and a curated list

Theme: learn from two outside references (Cargo's skill bundle and its Manifest template, and lastmile-ai's `mcp-agent` workflow patterns), and turn what we learn into Arkitype conventions for **multi-day, batched, parallel workflows** such as the IntelCraft standard training sequence: **explore → seek → gather → organize → understand → generate**.

| Issue | Title | Spec | Status | Depends on |
|---|---|---|---|---|
| [#8](https://github.com/Anant/arkitype/issues/8) | Define workflows that are maintainable as Arkitype | [0008-workflow-patterns.md](docs/issues/0008-workflow-patterns.md) | Spec ready | #9 review (input), #16 folder convention (soft) |
| [#9](https://github.com/Anant/arkitype/issues/9) | Review and learn from Cargo Manifest | [0009-cargo-manifest-review.md](docs/issues/0009-cargo-manifest-review.md) | Spec ready | none |
| [#10](https://github.com/Anant/arkitype/issues/10) | Start managing an awesome list | [0010-awesome-list.md](docs/issues/0010-awesome-list.md) | Spec ready | the 140-item vetted source list (open question) |

Recommended build order: **#9 → #8 → #10**. #9 is a reading-and-decisions task whose output feeds the opinion mechanics #8 adopts. #10 can run in parallel with either once the vetted source list is located.

### Running in parallel with Wave 1 (other sessions; not in this wave)

These are being worked on separately. Wave 1 work must not edit their files.

| Issue | Title | Area it owns |
|---|---|---|
| [#19](https://github.com/Anant/arkitype/issues/19) | Copy-paste bootstrap prompts per platform with read-only guardrail | prompts |
| [#15](https://github.com/Anant/arkitype/issues/15) | Simpler one-page examples (150–650 words) | `examples/` |
| [#14](https://github.com/Anant/arkitype/issues/14) | `.arkitype/NotionCollector.md` copy-paste prompt | `.arkitype/` prompts |

Wave 1 specs therefore put new material under `docs/`, `.knowledge/`, and a new top-level `AWESOME.md`, and leave `plugins/`, `examples/`, `.arkitype/` prompts, and any validator code alone.

## Proposed later waves (not yet specced)

Grouping only; each wave gets its own planning pass and specs before work starts.

### Wave 2 — Core vocabulary and layout

- [#24](https://github.com/Anant/arkitype/issues/24) Core architecture: universal seed prompt and opinionated schema
- [#12](https://github.com/Anant/arkitype/issues/12) 00 is the override layer: rename `SITE PROFILE` to `PROFILE`
- [#17](https://github.com/Anant/arkitype/issues/17) Layer glossary and aliases (information/process), plus no-DB guidance
- [#11](https://github.com/Anant/arkitype/issues/11) Structure/Process/State/Reference form
- [#16](https://github.com/Anant/arkitype/issues/16) Output folder convention (`.arkitype` vs `arkitype`)
- [#23](https://github.com/Anant/arkitype/issues/23) Template for non-software systems

### Wave 3 — Extraction quality

- [#18](https://github.com/Anant/arkitype/issues/18) Running-UI capture and code-vs-preview diff
- [#20](https://github.com/Anant/arkitype/issues/20) Standard findings output (open questions, gaps, placeholders, confidence)
- [#21](https://github.com/Anant/arkitype/issues/21) Layer selection / merge plan and arkitype-to-arkitype diff

### Wave 4 — Packaging and governance

- [#22](https://github.com/Anant/arkitype/issues/22) Agent Skill / MCP packaging with validator and quick-scan mode
- [#26](https://github.com/Anant/arkitype/issues/26) File governance module
- [#7](https://github.com/Anant/arkitype/issues/7) Scaffold for the AI Operations Metadata Manager PRD
- [#13](https://github.com/Anant/arkitype/issues/13) Research: landscape of comparable meta-languages

Wave 1 outputs feed later waves: the workflow schema from #8 is an input to #24 and #11, the awesome list from #10 gives #13 a starting corpus, and the lint ideas recorded in #9 feed the validator in #22.
