# 0009 — Review and learn from Cargo Manifest

| | |
|---|---|
| Issue | [#9](https://github.com/Anant/arkitype/issues/9) |
| Wave | W1-ARK |
| Status | Spec ready |
| Suggested branch | `w1-ark/9-cargo-manifest-review` off `dev` |
| Target branch | `dev` |
| Type | Research + decisions (docs-only) |

## Problem

Original issue text:

> https://github.com/getcargohq/cargo-manifest
>
> provides an opinionated way of doing GTM flows, we have our ideas with explore, seek, gather, organize, understand, and generate
>
> the way they are managing their opinions could be of interest

The ask is not "copy Manifest". It is: study **how Manifest encodes and enforces its opinions** in a plain-text repo that agents operate, and decide which of those mechanisms Arkitype should adopt for its own opinions (the four workspace folders, the 00–04 layers, and the IntelCraft sequence explore → seek → gather → organize → understand → generate).

## Context (found during planning)

`getcargohq/cargo-manifest` is an MIT-licensed template, "GTM as Code": one repository holding what a company knows, what it is trying to do, and what runs in production. Its layers:

| Manifest layer | Holds | Nearest Arkitype home |
|---|---|---|
| `plan/` (company-plan, strategy, outcomes) | The destination and measurable outcomes | `00-arkitype` profile + `.manage/ROADMAP.md` |
| `context/<domain>/` (icp, persona, jtbd, objection, proof, signal, alternative, motion, client, insight, global) | Durable claims agents read before acting | `.knowledge/` |
| `initiatives/` | Bounded efforts with owner, deadline, true/false success criteria | `.manage/` dated items |
| `cadence/` (weekly, log, carryover.md) | Operating rhythm | `.manage/` (no equivalent today) |
| `.agents/skills/` | Repo procedures agents run | `plugins/arkitype/skills/` |
| `infra/` | What runs, declared as code and deployed on merge | `01`–`04` layer specs |
| `evals/` | promptfoo regression suites for prompts | none today |
| `outputs/YYYY-MM-DD-<slug>/` | Append-only run archive, "accumulating memory" | `.archive/` (partly) |
| `scratch/` | Gitignored personal space | none |

Mechanisms Manifest uses to carry its opinions (the actual subject of this issue):

1. **One canonical contract file** (`AGENTS.md`), with the hard guardrails restated per tool: `.cursor/rules/*.mdc`, `.codex/hooks/`, `.claude` settings, `CLAUDE.md`, `llms.txt`.
2. **Enforcement by hooks, not prose**: `deny-local-deploy.py` blocks a forbidden command in Cursor and Codex.
3. **A `_template.md` beside every repeating artifact**; singletons ship as skeletons (headings and rules, no content). "Do not invent frontmatter fields."
4. **Admission rules for knowledge**: one claim per file, required frontmatter (`title`, `description`, optional `references:`), and "a claim earns its place after showing up independently at least twice; once is an anecdote, put it in `insight/`".
5. **Strict dependency direction**: `infra/` reads `context/`; skills read everything; `outputs/` is written by everything and read only as memory; nothing depends on `outputs/`.
6. **Append-only history**: outputs are never rewritten; corrections are dated addenda. Initiative logs are append-only too.
7. **Graduation path**: learnings move from `outputs/` up to `context/` during a weekly review, with the output entry cited as evidence.
8. **CI lints** for the conventions: `lint-context.ts`, `lint-outputs.ts`, `check-copy.ts`.
9. **Absolute dates** in filenames and content (`2026-07-14`, never "Tuesday").
10. **Motion vs play naming**: the narrative (motion, in `context/`) is named differently from its implementation (play, in `infra/`) so the two are never confused.

The companion `getcargohq/cargo-skills` bundle (19 skills, grouped in `skills.sh.json` as router → onboarding → outcome → run/build → surfaces → data → AI/knowledge → ship/administer) shows the same habit at the skill level: a **router skill loaded first**, and grouped entry points.

## Goal

A written review that ends in decisions: for each Manifest mechanism, **ADOPT**, **ADAPT**, or **SKIP** for Arkitype, with a reason and a follow-up issue where work is needed. Plus a mapping of a GTM flow onto explore → seek → gather → organize → understand → generate, to test whether our sequence covers what Manifest's layers cover.

## Non-goals

- No changes to Arkitype's folders, prompts, plugin, examples, or validator in this issue. Decisions here become follow-up issues.
- No adoption of Cargo's platform, CLI, or `infra/` TypeScript. Manifest's "Cargo is optional" stance is noted but not evaluated as a product.
- No copying of Manifest text into Arkitype. If a later issue reuses wording, it carries the MIT notice.

## Deliverables

| Path | What |
|---|---|
| `.knowledge/reviews/2026.12.cargo-manifest.review.md` | The review: summary, layer map, mechanism table with decisions, IntelCraft mapping, follow-ups |
| `ROADMAP.md` | Update the #9 row status, and list follow-up issues under the right later wave |

The date prefix follows the repo's `YYYY.MM.DD` convention (month precision is enough here). Use the build date if it differs.

## Design

### Review document outline

```markdown
---
title: Review — Cargo Manifest (getcargohq/cargo-manifest)
description: How Manifest encodes its opinions, and what Arkitype adopts
source: https://github.com/getcargohq/cargo-manifest
source_commit: <sha read>
license: MIT
reviewed: YYYY-MM-DD
issue: https://github.com/Anant/arkitype/issues/9
---

## Summary            (5 lines max: what it is, the three mechanisms worth taking)
## Layer map          (Manifest layer → Arkitype home → gap)
## Opinion mechanisms (table below)
## GTM flow through explore → seek → gather → organize → understand → generate
## What we do not take, and why
## Follow-up issues
```

### Mechanism decision table (starting proposal; the reviewer confirms or changes each)

| # | Mechanism | Proposed decision | Why | Follow-up |
|---|---|---|---|---|
| 1 | Canonical `AGENTS.md` + per-tool restatement | ADOPT | Arkitype already targets several agent tools; one contract avoids drift | New issue: add `AGENTS.md` contract; coordinate with #19 prompts |
| 2 | Hooks that block forbidden actions | ADAPT | Useful for the read-only extraction guardrail; keep it optional and tool-neutral | Feed into #19 and #22 |
| 3 | `_template.md` beside each repeating artifact | ADOPT | Cheapest way to make an opinion copyable by non-engineers | Feed into #23 and #26 |
| 4 | One claim per file + "seen twice" admission rule | ADAPT | Fits `.knowledge/` ("true and eternal"); the twice rule maps to Knowledge vs Manage | Feed into #24 |
| 5 | Strict dependency direction between layers | ADOPT | Matches knowledge → arkitype → manage → archive; write it down | Feed into #24 |
| 6 | Append-only outputs with dated addenda | ADOPT | Matches `.archive/`; needed for the multi-day runs in #8 | #8 uses it |
| 7 | Weekly graduation from outputs to context | ADAPT | Good loop; Arkitype names it "archive → knowledge" | Feed into #26 |
| 8 | CI lints for conventions | ADAPT | Wanted, but lives with the validator | Feed into #22 |
| 9 | Absolute dates | ADOPT | Already the `YYYY.MM.DD` convention; make it a rule | Feed into #16 |
| 10 | Narrative vs implementation naming (motion vs play) | ADOPT as pattern | Arkitype has the same split: a stage in prose (03-software) vs the agent/skill that runs it | Feed into #8 and #17 |
| 11 | Router skill loaded first (cargo-skills) | ADAPT | A single entry skill for the arkitype plugin | Feed into #22 |
| 12 | `scratch/` gitignored personal space | SKIP for now | Not needed until multi-user repos | — |

### IntelCraft mapping (to fill in during the review)

Take one Manifest GTM job, for example "build and verify a list of 50 target accounts and draft first-touch emails", and record which Manifest layer each step touches and which IntelCraft stage it is:

| IntelCraft stage | GTM example step | Manifest layer touched |
|---|---|---|
| explore | Decide the ICP slice and the question | `plan/`, `context/icp/` |
| seek | Search providers for candidate accounts | skills → `infra/` tools |
| gather | Pull and enrich records in batches | `outputs/<run>/` |
| organize | Dedupe, normalize, segment | `infra/` models/segments |
| understand | Score, qualify, pick | `context/signal/`, evals |
| generate | Draft outreach in the company's voice | `context/global/` tone, outputs |

The review states where our six stages cover Manifest's layers, and where they do not (expected gap: Manifest's **cadence** has no stage; it is the rhythm around the stages, which #8 should model as a schedule, not a seventh stage).

## Acceptance criteria

- [ ] `.knowledge/reviews/2026.12.cargo-manifest.review.md` exists with the frontmatter and sections above, and records the commit SHA reviewed.
- [ ] Every row of the mechanism table has a decision (ADOPT, ADAPT, SKIP) and a one-line reason.
- [ ] Every ADOPT or ADAPT row names a follow-up: an existing issue number or a new issue that was opened.
- [ ] The IntelCraft mapping table is filled in for at least one end-to-end GTM job and names the coverage gaps.
- [ ] No text is copied from Manifest beyond short quotes with attribution; the review notes the MIT license.
- [ ] No files outside the deliverables are changed.
- [ ] `ROADMAP.md` lists the follow-ups.

## Tasks

1. Clone `getcargohq/cargo-manifest` (read-only) and record the commit SHA.
2. Read `README.md`, `AGENTS.md`, `CLAUDE.md`, every layer `README.md`, every `_template.md`, `.cursor/rules/`, `.codex/` and `.cursor/` hooks, and `scripts/ci/*`.
3. Skim `getcargohq/cargo-skills`: `skills.sh.json` groupings, the `cargo` router skill, and one domain skill's `references/` layout.
4. Fill in the layer map and mechanism table; change proposed decisions where the reading disagrees.
5. Walk one GTM job through the six IntelCraft stages and record gaps.
6. Open follow-up issues (or link existing ones) and update `ROADMAP.md`.
7. Open a PR to `dev`.

## Dependencies and coordination

- None blocking. Output is an input to [#8](0008-workflow-patterns.md) (append-only runs, narrative vs implementation) and to #22, #24, #26.
- Parallel sessions own #19 (prompts) and #15/#14 (examples, Notion collector prompt). Do not edit `plugins/`, `examples/`, or `.arkitype/` prompt files; propose changes to them as follow-ups.

## Open questions

1. **Should Arkitype ship an `AGENTS.md` at repo root?** Default: propose it as a follow-up; do not add it in this issue.
2. **Is "GTM" a target domain for Arkitype examples, or only a reference?** Default: reference only; the IntelCraft sequence is the domain-neutral frame.
