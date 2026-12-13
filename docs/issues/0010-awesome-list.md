# 0010 — Start managing an awesome list

| | |
|---|---|
| Issue | [#10](https://github.com/Anant/arkitype/issues/10) |
| Wave | W1-ARK |
| Status | Spec ready (one blocking open question) |
| Suggested branch | `w1-ark/10-awesome-list` off `dev` |
| Target branch | `dev` |
| Type | Curation (docs-only) |

## Problem

Original issue text:

> add to this the 140 that are already vetted
>
> https://github.com/getcargohq/cargo-skills
>
> no more than 140 in 5-10 categories that are unique

Arkitype needs a curated, maintained list of the agent skills, plugins, templates, and references worth knowing about when building with Arkitype. Hard constraints from the issue: **at most 140 entries**, grouped into **5 to 10 categories**, entries and categories **unique** (no duplicates, no overlapping categories). It starts from an existing vetted set of about 140 items plus `getcargohq/cargo-skills`.

## Context (found during planning)

- `getcargohq/cargo-skills` (MIT) is a bundle of 19 agent skills on the skills.sh standard, plus 2 agents and hooks. Its `skills.sh.json` already groups them: router (`cargo`), onboarding (`cargo-quickstart`), outcome (`cargo-gtm`), run and build (orchestration, diagnostics, observability, analytics, billing), surfaces (`cargo-mcp`), data (storage, segmentation, connection), AI and knowledge (ai, content, context), ship and administer (hosting, project, mailbox-management, workspace-management). The README also cites 150+ integrations and 50+ data providers; those are platform integrations, not skills.
- **The "140 already vetted" list is not in this repo** and is not linked from the issue. It is most likely a list the issue owner keeps elsewhere. This is the blocking open question below.
- This repo already ships its own skills and agents (`plugins/arkitype/`: `rfp-proposal-responder`, `domain-to-diligence`, `opportunity-finder`; agents `project-arkitekt`, `project-manager`, `project-cleaner`). They are candidates for the list.
- Reference repos from Wave 1: `getcargohq/cargo-manifest` (#9), `lastmile-ai/mcp-agent` (#8).

## Goal

A single curated list, `AWESOME.md`, at most 140 entries in 5–10 non-overlapping categories, with a written inclusion standard and a light review process so it stays at quality as it changes.

## Non-goals

- No installer, sync script, or link checker code in this issue (validator work belongs to #22). Checks are manual and listed below.
- No vendoring of third-party skill content into this repo. Entries link out.
- No change to `plugins/arkitype/` or the marketplace config.

## Deliverables

| Path | What |
|---|---|
| `AWESOME.md` | The list: intro, inclusion standard, categories, entries |
| `docs/awesome/CONTRIBUTING.md` | How to propose, vet, replace, and remove an entry; the 140 cap rule |
| `docs/awesome/candidates.md` | Working sheet: every candidate considered, with decision and reason (includes rejected and waitlisted items) |
| `README.md` | One line linking to `AWESOME.md` under a "See also" or similar heading |
| `ROADMAP.md` | Update #10 status |

## Design

### Categories (proposal: 7, within the 5–10 limit)

Categories follow the work a builder does, so each item has one obvious home. Each category has a one-sentence scope and a soft budget so the 140 cap is spread out.

| # | Category | Scope (an item goes here if it mainly…) | Soft budget |
|---|---|---|---|
| 1 | Specs and meta-languages | describes systems as text for agents (Arkitype-like formats, PRD/spec templates, llms.txt) | 15 |
| 2 | Skills and plugin bundles | packages agent skills or plugins for a domain (e.g. cargo-skills, arkitype plugin) | 30 |
| 3 | Workflows and orchestration | runs multi-step or multi-agent work (mcp-agent and similar) | 20 |
| 4 | Knowledge and context | stores, structures, or retrieves what an organization knows (context repos, knowledge graphs) | 20 |
| 5 | Data gathering and enrichment | finds, fetches, enriches, or verifies outside data (sourcing, scraping, enrichment waterfalls) | 20 |
| 6 | Evals, guardrails, and governance | tests prompts, enforces rules, or governs files and agents | 15 |
| 7 | Templates and examples | gives a ready repo or worked example to start from (e.g. cargo-manifest) | 20 |

Total soft budget: 140. Budgets can shift between categories; the total cannot exceed 140.

Uniqueness rules:

- An entry appears **once**, in the category matching its **main** purpose. Secondary purposes go in tags.
- A bundle is **one** entry (cargo-skills is one entry, not 19). Individual skills inside a bundle are listed only if they are notable on their own, and then the bundle entry is not duplicated by them.
- Two categories may not have the same scope sentence; if a new item fits two equally, the scope sentences are tightened rather than adding a category.

### Entry format

```markdown
- **[cargo-skills](https://github.com/getcargohq/cargo-skills)** — 19 GTM-engineering skills (sourcing, enrichment, scoring, CRM sync) for Claude Code, Codex, Cursor. `MIT` `skills.sh` `gtm` · vetted 2026-12
```

One line per entry: bold linked name, an em dash, one sentence saying what it does (not marketing copy), license, 1–3 tags, and the month it was last vetted. Entries within a category are alphabetical.

### Inclusion standard (written into `AWESOME.md`)

An item is listed only if all are true:

1. Public and reachable at the time of vetting.
2. Has a stated license.
3. Maintained: a commit or release in the last 12 months, or explicitly marked "stable, complete".
4. Someone on the team has used or read it closely enough to write the one-line description from their own understanding.
5. Adds something no current entry already covers; otherwise it replaces the weaker entry.

### Keeping it at 140

- At 140 entries, adding one means removing or replacing one in the same PR. The PR says which and why.
- Every entry is re-vetted at least once a year; entries that fail the standard move to the "removed" section of `docs/awesome/candidates.md` with the reason.

### `candidates.md` sheet

```markdown
| Name | URL | Proposed category | Decision | Reason | Vetted by | Date |
|---|---|---|---|---|---|---|
| cargo-skills | https://github.com/getcargohq/cargo-skills | Skills and plugin bundles | IN | Well-structured skills.sh bundle with router skill | <name> | 2026-12 |
```

Decisions: `IN`, `WAITLIST` (good but over budget), `OUT` (fails the standard), `REMOVED` (was in, no longer).

## Acceptance criteria

- [ ] `AWESOME.md` exists with an intro, the inclusion standard, the 140 cap rule, and 5–10 categories each with a scope sentence.
- [ ] Total entries ≤ 140; each category has at least 3 entries; no URL appears twice.
- [ ] Every entry follows the entry format, including license and vetted month.
- [ ] `cargo-skills`, `cargo-manifest`, `mcp-agent`, and the Arkitype plugin are each listed once.
- [ ] Every item from the 140-item vetted source list appears in `docs/awesome/candidates.md` with a decision.
- [ ] `docs/awesome/CONTRIBUTING.md` explains propose → vet → replace/remove.
- [ ] Manual checks done and recorded in the PR description: entry count per category, duplicate URL check, every link opened once.
- [ ] No files outside the deliverables are changed; no scripts added.

## Tasks

1. Get the 140-item vetted source list from the issue owner (see open question 1).
2. Put every candidate (the 140, cargo-skills, Wave 1 references, the arkitype plugin) into `docs/awesome/candidates.md`.
3. Confirm or adjust the categories against the real candidates; keep 5–10 and keep scopes non-overlapping.
4. Vet each candidate against the inclusion standard; assign category and decision.
5. Write `AWESOME.md` from the `IN` rows; write `docs/awesome/CONTRIBUTING.md`.
6. Run the manual checks; add the README link; update `ROADMAP.md`; open a PR to `dev`.

## Dependencies and coordination

- Blocked on open question 1 for the full list. Without it, the PR can ship the structure, standard, and the Wave 1 entries, marked "seed".
- Feeds #13 (research on comparable meta-languages) with a starting corpus for category 1.
- An automated link/count check is a follow-up for the validator in #22.
- Parallel sessions own #19 (prompts) and #15/#14 (examples, Notion collector prompt). Do not edit `plugins/`, `examples/`, or `.arkitype/` prompt files. The README change here is a single added link line.

## Open questions

1. **Where is the "140 already vetted" list?** (Blocking for the full list.) Default if no answer: ship the structure plus seed entries and leave the issue open.
2. **Does "140" mean the list's maximum size, or that the vetted set has 140 items that should all go in?** Default: both are read as a cap of 140, and the vetted set competes for the slots on the same standard as any other candidate.
3. **Top-level `AWESOME.md`, or a separate repository later?** Default: `AWESOME.md` in this repo until it needs its own release cycle.
4. **Name**: "awesome list" or something on-brand? Default: `AWESOME.md` titled "Awesome Arkitype".
