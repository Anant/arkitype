# 0008 — Define workflows that are maintainable as Arkitype

| | |
|---|---|
| Issue | [#8](https://github.com/Anant/arkitype/issues/8) |
| Wave | W1-ARK |
| Status | Spec ready |
| Suggested branch | `w1-ark/8-workflow-patterns` off `dev` |
| Target branch | `dev` |
| Type | Design (docs-only) |

## Problem

Original issue text:

> https://github.com/lastmile-ai/mcp-agent/tree/main/docs/workflows
>
> must be able to run intelcraft standard training - explore, seek, gather, organize, understand, generate , in ways with parallel, etc. aggregator, etc.
>
> How do these strategies manifest in the file system and data flows as we are talking about days of work that happen in sequences of batches, or paralel processing

Arkitype can describe what a system **is** (00–04 layers). It has no standard way to describe a **workflow** the system runs: which steps, in what order, which run in parallel, how results are combined, and where every step's inputs and outputs live on disk, for work that spans days and many batches and must survive restarts and hand-offs between people and agents.

## Context (found during planning)

### mcp-agent workflow patterns

`lastmile-ai/mcp-agent` (docs/workflows) implements the patterns from Anthropic's *Building Effective Agents* plus OpenAI's Swarm, each exposed as a composable LLM so patterns nest:

| Pattern | What it does |
|---|---|
| **Parallel** (fan-out / fan-in) | Several agents work on the same input at once; an aggregator (fan-in agent) combines their results |
| **Router** | Sends a request to the best handler: an agent, an MCP server, or a function |
| **Intent classifier** | Labels a request with an intent and a confidence, without executing |
| **Evaluator-optimizer** | One agent drafts, another rates against criteria; loop until a minimum rating |
| **Orchestrator** | A planner splits an objective into steps with dependencies, dispatches workers, synthesizes |
| **Deep orchestrator** | Orchestrator plus a task queue, memory/knowledge store, budget manager (tokens, cost, time), and replanning |
| **Swarm** | Agents hand off control to each other with context preserved |

These are runtime (in-process) patterns. They say nothing about files, batches, or multi-day state. That gap is what this issue fills.

### IntelCraft standard training sequence

Six stages: **explore → seek → gather → organize → understand → generate**. Arkitype already uses these names (see the `explore-*`, `gather-*`, `organize-*`, `understand-*` skills in `examples/tekt.observer/03b-agent-skills.md`).

### Lessons carried in from #9 (Cargo Manifest)

Append-only run archives (`outputs/YYYY-MM-DD-<slug>/` with a README stating what ran and the result), corrections as dated addenda, a `_template` beside each repeating artifact, and the split between the **narrative** of a move and the **implementation** that runs it. See [0009](0009-cargo-manifest-review.md).

## Goal

A tool-neutral convention, written in Arkitype's own style (markdown + fenced YAML), that lets anyone:

1. **Declare** a workflow as stages composed from a small pattern vocabulary.
2. **Run** it over days in batches or in parallel, by any mix of people and agents, with every step's state visible on disk.
3. **Resume** after interruption without redoing finished batches.
4. **Maintain** it: change a stage without rewriting the rest, and review the change as a diff.

The IntelCraft sequence must be expressible as a worked example.

## Non-goals

- No runtime, scheduler, or executor code. The convention must be runnable by hand or by an agent reading the files.
- No dependency on mcp-agent, Temporal, or any orchestration library. Mapping notes only.
- No change to the 00–04 layer definitions (that is #24 / #17). This spec adds a workflow section that sits inside `03-software`.
- No new example folder under `examples/` in this issue (another session owns #15). The worked example lives in the spec document itself.

## Deliverables

| Path | What |
|---|---|
| `.knowledge/arkitype.workflows.md` | The convention: pattern vocabulary, workflow YAML schema, run folder layout, state rules, IntelCraft worked example, mapping table to mcp-agent |
| `ROADMAP.md` | Update #8 status; list follow-ups |

## Design

### 1. Pattern vocabulary

Seven step kinds. Every stage in a workflow is exactly one of these; kinds nest.

| Kind | Meaning | mcp-agent analogue |
|---|---|---|
| `step` | One unit of work, one output | single agent call |
| `sequence` | Child steps run in order; each reads the previous output | chained calls |
| `map` | Same step over every item of an input set, in **batches**; results collected | parallel over data (not in mcp-agent) |
| `parallel` | Different steps over the **same** input at once, then an `aggregate` step | Parallel (fan-out/fan-in) |
| `route` | Pick one child step per input based on a rule or classifier | Router / Intent classifier |
| `refine` | Draft → evaluate against criteria → revise, until a threshold or max rounds | Evaluator-optimizer |
| `plan` | Produce the list of child steps at run time, write it to disk, then execute it | Orchestrator / Deep orchestrator |

`map` is the key addition for "days of work in sequences of batches". `parallel` is about **perspectives**; `map` is about **volume**.

Handoffs (Swarm) are modeled as a `route` whose targets are agents; no separate kind.

### 2. Where a workflow is declared

The narrative of a workflow (why, who, when) goes in prose in `.arkitype/03-software.md` under a `## Workflows` heading. The structure goes in a fenced YAML block in the same section, or in `.arkitype/workflows/<name>.md` when there are several. (If #16 changes `.arkitype/` to another folder name, follow #16.)

```yaml
workflow:
  name: intelcraft-standard-training
  version: 1
  description: Train on a topic from question to generated material.
  inputs:
    topic: { type: string, required: true }
    sources: { type: file, path: inputs/sources.yaml }
  budget: { days: 5, max_parallel: 4, max_cost_usd: 50 }   # optional
  stages:
    - id: 01-explore
      kind: plan
      does: Frame the question, list sub-questions and candidate source types.
      writes: plan.yaml
    - id: 02-seek
      kind: parallel
      over: 01-explore/plan.yaml#sub_questions
      branches: [web-search, library-search, expert-list]
      aggregate: { does: Merge and dedupe candidate sources, writes: candidates.yaml }
    - id: 03-gather
      kind: map
      over: 02-seek/candidates.yaml#items
      batch_size: 25
      step: { does: Fetch and store each source with provenance, writes: "items/{item_id}.md" }
    - id: 04-organize
      kind: step
      does: Normalize, tag, and cluster gathered items. Deterministic where possible.
      writes: index.yaml
    - id: 05-understand
      kind: parallel
      branches: [summarize, critique, connect-to-prior-knowledge]
      aggregate: { does: Write the synthesis with open questions, writes: synthesis.md }
    - id: 06-generate
      kind: refine
      does: Produce the training material.
      criteria: [accurate, cites-sources, fits-audience]
      max_rounds: 3
      writes: output/
  schedule:                       # the rhythm around the stages, not a stage
    cadence: daily
    checkpoint: end-of-day        # write status, carry over unfinished batches
```

Rules:

- `id` is `NN-<name>`, so folders sort in run order.
- `over:` points at a file (and optional key) written by an earlier stage. That pointer **is** the data flow; there is no hidden state.
- `does:` is prose for a person or an agent. Which agent or skill implements it is named separately (`by: skill:gather-curate-items`), so the narrative can stay while implementations change.
- `schedule` models cadence (from the #9 review); it is not a seventh stage.

### 3. Run folder layout (how it manifests on disk)

One folder per run, under `.manage/` while active, moved to `.archive/` when done. Date prefix follows the repo's `YYYY.MM.DD` convention.

```
.manage/runs/2026.12.14.intelcraft-standard-training.<topic-slug>/
├── run.yaml                 # workflow name+version, inputs, started, status, owner
├── README.md                # what ran, headline result, where outputs are (filled at end)
├── log.md                   # append-only dated entries; who did what
├── inputs/
├── 01-explore/
│   ├── stage.yaml           # status, started, finished, by
│   └── plan.yaml
├── 02-seek/
│   ├── stage.yaml
│   ├── branches/web-search/…  branches/library-search/…  branches/expert-list/…
│   └── candidates.yaml      # aggregate output
├── 03-gather/
│   ├── stage.yaml
│   ├── batches/
│   │   ├── batch-0001/ { batch.yaml, items/…, errors.yaml }
│   │   └── batch-0002/ …
│   └── items/               # collected results (or an index pointing into batches)
├── 04-organize/ …
├── 05-understand/ …
└── 06-generate/
    ├── rounds/round-1/ { draft/, evaluation.yaml }  round-2/ …
    └── output/
```

### 4. State rules (resumability)

- Every `stage.yaml` and `batch.yaml` has `status: pending | running | done | failed | skipped`, plus `started`, `finished`, `by`, and `attempts`.
- A stage may start only when every stage it reads from is `done`.
- `map` batches are **idempotent**: a batch is redone only if its status is not `done`. A resumed run scans for the first non-`done` batch.
- `max_parallel` caps concurrent batches or branches. Running in parallel means several people or sessions each claim a batch by setting `status: running` and `by:`, and committing that before working (a commit is the lock).
- Outputs inside a `done` stage are never rewritten. A correction is a new dated file plus a `log.md` entry (append-only, from #9).
- Large raw data stays out of git; the batch folder holds a pointer file with the location and a checksum.
- At each `checkpoint`, unfinished batches are listed in `run.yaml#carryover` so the next day starts there.
- When the run's final stage is `done`, fill `README.md`, set `run.yaml#status: done`, and move the folder to `.archive/`. Durable conclusions graduate to `.knowledge/` with the run cited as evidence.

### 5. Mapping table for the convention doc

The convention doc includes a table mapping each mcp-agent pattern to an Arkitype kind and a note on what mcp-agent keeps in memory versus what Arkitype writes to disk (for example: Deep orchestrator's memory store → `01-explore/plan.yaml` + `log.md`; budget manager → `workflow.budget` + per-batch cost in `batch.yaml`).

## Acceptance criteria

- [ ] `.knowledge/arkitype.workflows.md` exists and defines the seven step kinds, each with a one-paragraph definition and a minimal YAML example.
- [ ] It defines the workflow YAML schema fields (`name`, `version`, `inputs`, `budget`, `stages[].id|kind|does|by|over|writes|branches|aggregate|batch_size|criteria|max_rounds`, `schedule`) with types and which are required.
- [ ] It defines the run folder layout and the state rules above, including how parallel work is claimed and how a resumed run finds where to continue.
- [ ] It contains the full IntelCraft worked example (all six stages) using at least `plan`, `parallel`, `map`, and `refine`.
- [ ] It contains the mcp-agent mapping table covering all seven mcp-agent patterns.
- [ ] A reader can follow one batch of `03-gather` from `over:` pointer to `batch.yaml` to collected items without reading code.
- [ ] No files outside the deliverables are changed; no executable code is added.

## Tasks

1. Read the mcp-agent workflow docs (overview, parallel, router, intent-classifier, evaluator-optimizer, orchestrator, deep-orchestrator, swarm) and note each pattern's inputs, outputs, and in-memory state.
2. Read the #9 review once it exists; carry over the append-only and narrative-vs-implementation decisions.
3. Write `.knowledge/arkitype.workflows.md` in this order: vocabulary → declaration schema → run layout → state rules → IntelCraft example → mapping table → open questions.
4. Dry-run the convention by hand: create a throwaway run folder in a scratch location (not committed), walk two `map` batches and one `refine` round, and fix any rule that was ambiguous.
5. Update `ROADMAP.md` and open a PR to `dev`.

## Dependencies and coordination

- Input: [0009](0009-cargo-manifest-review.md). If #9 is not merged yet, use the mechanisms listed in its Context section.
- Soft dependency: #16 (output folder name). Write paths as `.arkitype/` and `.manage/` and note that #16 may rename them.
- Feeds: #24 (seed schema), #11 (Structure/Process/State/Reference: workflows are the Process part, run folders the State part), #22 (validator can lint `stage.yaml` and `batch.yaml`).
- Parallel sessions own #19 (prompts) and #15/#14 (examples, Notion collector prompt). Do not add folders under `examples/` or edit `plugins/` or `.arkitype/` prompt files.

## Open questions

1. **Do active runs live in `.manage/runs/` or a new top-level `runs/` folder?** Default: `.manage/runs/`, since active work belongs in Manage and finished work moves to Archive.
2. **Should `map` batch claims use git commits as the lock, or an external tracker?** Default: git commit, with a note that a tracker can mirror it.
3. **Is the IntelCraft sequence always six stages, or can stages repeat (for example seek → gather twice)?** Default: allow repeats by giving each a new `NN-` id (`02-seek`, `03-gather`, `04-seek`, …).
