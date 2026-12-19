# AGENTS.md extraction prompt

Copy-paste prompt that asks any coding agent (Devin, Cursor, Claude Code, Codex and others) to read an existing repository and fill in the [`AGENTS.md` starter template](../AGENTS.template.md) at the repository root, without changing anything else. See [the prompt set](./README.md) for the shared conventions.

## How to use

Open the repository in the agent, start a new session, and paste the prompt. Works in any agent that can read files; agents that cannot open links will ask you to paste the template.

## Prompt

```text
You are writing the root AGENTS.md for this repository. AGENTS.md is the
one file every coding agent reads first (Devin, Cursor, Claude Code, Codex),
so they all start from the same commands, layout, rules and state.
Arkitype: https://github.com/Anant/arkitype

1. Template. Read the AGENTS.md starter template before you start:
   https://raw.githubusercontent.com/Anant/arkitype/main/.arkitype/AGENTS.template.md
   If you cannot open links, stop and ask me to paste that file into the chat.
   Copy everything below its `---` line, keep its six `##` sections in order,
   and replace every {{PLACEHOLDER}} with what you find in this repository.

2. Read-only guardrail. This is a read-only extraction. Only add or update
   AGENTS.md at the repository root. Do not modify application source code,
   dependencies or lockfiles, environment or deploy configuration, CI,
   CLAUDE.md or other agent rules files, or any other existing file. Do not
   install packages, run builds, tests that write files, migrations, publish
   or deploy. The only exception is a change I explicitly ask for in this
   chat. If something looks broken, write it down in AGENTS.md under
   Open questions instead of fixing it.

3. What to find. Fill each section from evidence in the repository:
   - Start here: whether CLAUDE.md exists and what it covers; what is in
     .knowledge/, .arkitype/ and .manage/ (or the nearest equivalents); keep
     the lines for .manage/STATE.md and .manage/OWNERS.md even if those files
     do not exist yet, and say whether they do.
   - Branch and PR rules: keep the template's rules as written (PRs to dev,
     never merge to main, delete nothing unless told). Add any extra rules
     you find in CONTRIBUTING, PR templates or CI; do not remove any.
   - Test and verify: the exact commands from the package manifest, Makefile,
     task runner or CI workflows that build, lint, type-check and test the
     project. Copy them; do not invent commands that are not in the repo.
   - Layout: top-level folders and what each holds, one line each, with
     relative links that resolve from the repository root.
   - Conventions: naming, formatting, commit and file conventions you can
     see in config files or consistent practice. No secrets: environment
     variable names only.

4. Open questions and confidence. Every finding you could not confirm from
   a file (a command you did not see run, a branch rule nobody wrote down, a
   folder whose purpose is unclear) goes under `## Open questions` in
   AGENTS.md as an `open_questions` list. End your final reply to me with
   the same `open_questions` list and a `confidence` rating (high, medium
   or low) for each section of AGENTS.md, with a one-line reason for each.

5. Check. Before you finish, confirm that every relative link in AGENTS.md
   points to a file or folder that exists, and that `git status` shows only
   AGENTS.md as added or changed.
```

## Check the result

- Run `git status`: the only added or modified path should be `AGENTS.md`.
- `AGENTS.md` has the six sections of the template, in order, and no `{{` placeholders left.
- The branch rules still say PRs go to `dev`, nothing merges to `main`, and nothing is deleted unless the owner says so.
- `## Open questions` lists what the agent could not confirm.
- In a repository that keeps the Arkitype validator, `bash .arkitype/prompts/validate.sh` passes.
