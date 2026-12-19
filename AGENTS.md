# AGENTS.md: Arkitype

Arkitype is a standard vocabulary and file layout for describing a system so that people and agents can build, run and regenerate it. It originated in Rahul Singh's repository and now lives at Anant (`Anant/arkitype`).

This is the shared starting point for every agent (Devin, Cursor, Claude Code, Codex and others) and for people. Read it first, then follow the links. Arkitype layout: `.knowledge/` (what is true), `.arkitype/` (what the system is), `.manage/` (what is being done), `.archive/` (what was done).

## Start here

Read these in order before you change anything:

1. `CLAUDE.md`, if this repository has one: it does not yet, so this file is the root instruction file.
2. [`.knowledge/`](.knowledge/): enduring knowledge, starting with the one-page seed method in [`.knowledge/arkitype.seed.md`](.knowledge/arkitype.seed.md).
3. [`.arkitype/`](.arkitype/): the extraction method in [`.arkitype/README.md`](.arkitype/README.md) and the copy-paste prompts in [`.arkitype/prompts/`](.arkitype/prompts/README.md).
4. `.manage/STATE.md`: the live claim ledger. Who holds which lane, issue, branch and PR right now.
5. `.manage/OWNERS.md`: the path lock map. Which paths belong to which lane. Claim a lane before you edit files in it, and edit only paths your lane owns.

If `.manage/STATE.md` or `.manage/OWNERS.md` does not exist yet, do not invent a claim. Say so in your PR and ask the repository owner which lane to take. Until they exist, the wave plan in [`ROADMAP.md`](ROADMAP.md) and the specs in [`docs/issues/`](docs/issues/README.md) say which issues are in flight and which files each one owns.

## Branch and PR rules

- Branch from `dev`. Open every PR against `dev`.
- Never push to `main` and never merge into `main`. A maintainer promotes `dev` to `main`.
- Do not merge your own PR.
- Delete nothing (files, branches, issues, data) unless the repository owner tells you to in writing.
- One lane, one branch, one PR. Reference the issue in the PR body (`Fixes #N`).
- Do not edit files another in-flight issue owns; [`ROADMAP.md`](ROADMAP.md) lists them per wave.

## Test and verify

Run these before you open or update a PR, and paste the result in the PR body:

```bash
bash .arkitype/prompts/validate.sh
bash -n .manage/manage
python3 -m json.tool .claude-plugin/marketplace.json > /dev/null
python3 -m json.tool plugins/arkitype/.claude-plugin/plugin.json > /dev/null
```

`validate.sh` is the only check CI runs (the [`validate-prompts`](.github/workflows/validate-prompts.yml) workflow). It checks the bootstrap prompts, the agent prompts, and that every relative link in this file resolves. There is no application build or test suite: this repository is documentation, prompts and a Claude Code plugin.

## Layout

- [`.knowledge/`](.knowledge/): enduring knowledge and images (`assets/`).
- [`.arkitype/`](.arkitype/): the extraction method, long-form prompts (`NotionCollector.md`, `OpportunityFinder.md` and others), the [`AGENTS.md` template](.arkitype/AGENTS.template.md) and [`prompts/`](.arkitype/prompts/README.md) with `validate.sh`.
- [`.manage/`](.manage/README.md): day-to-day work and the `manage` script. `.manage/ROADMAP.md` is an older product requirements document, not the roadmap.
- [`.archive/`](.archive/): completed work in timestamped folders.
- [`docs/issues/`](docs/issues/README.md): implementation-ready specs, one per GitHub issue.
- [`examples/`](examples/): worked Arkitypes (`one-page/` seeds and the `tekt.observer` extraction).
- [`plugins/arkitype/`](plugins/arkitype/README.md) and [`.claude-plugin/`](.claude-plugin/marketplace.json): the Claude Code plugin and marketplace.
- [`.devcontainer/`](.devcontainer/devcontainer.json): a Dev Container with the Claude Code CLI.

## Conventions

- Markdown everywhere; structured specification goes in fenced YAML blocks.
- Date-prefixed files in `.manage/` use `YYYY.MM.DD`.
- Issue specs are `docs/issues/NNNN-<slug>.md`, in the shape [`docs/issues/README.md`](docs/issues/README.md) defines.
- The six platform bootstrap prompts share identical core text; only their "Platform notes" differ. See [`.arkitype/prompts/README.md`](.arkitype/prompts/README.md).
- No secrets in any file: environment variable names and shapes only.

## Open questions

- `.manage/STATE.md` and `.manage/OWNERS.md` are added by [Anant/arkitype#36](https://github.com/Anant/arkitype/issues/36). Until then, lanes are agreed in the issue or PR.
- Whether to add a root `CLAUDE.md` that imports this file (`@AGENTS.md`) so Claude Code loads it automatically.
