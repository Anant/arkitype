# AGENTS.md starter template

Copy everything below the line into `AGENTS.md` at the root of an Arkitype project, then replace every `{{PLACEHOLDER}}`. To fill it in from an existing repository without changing anything else, paste the [AGENTS.md extraction prompt](./prompts/agents-md.md) instead.

`AGENTS.md` is the one file every coding agent reads first: Devin, Cursor and Codex load it automatically, and Claude Code reads it when `CLAUDE.md` points to it. Keep it short. It points to deeper material; it does not repeat it.

Rules for the filled-in file:

- Keep the six `##` sections, in this order. Delete a placeholder line only if it does not apply, and say so in `## Open questions`.
- Every relative link must resolve from the repository root. Run `bash .arkitype/prompts/validate.sh` if the project keeps the Arkitype validator.
- No secrets: name environment variables, never their values.
- Leave the branch and PR rules as written unless the repository owner says otherwise.

---

# AGENTS.md: {{PROJECT_NAME}}

{{ONE_LINE_PURPOSE}}

This is the shared starting point for every agent (Devin, Cursor, Claude Code, Codex and others) and for people. Read it first, then follow the links. Arkitype layout: `.knowledge/` (what is true), `.arkitype/` (what the system is), `.manage/` (what is being done), `.archive/` (what was done).

## Start here

Read these in order before you change anything:

1. `CLAUDE.md`, if this repository has one: {{CLAUDE_MD_STATUS}}
2. `.knowledge/`: {{KNOWLEDGE_SUMMARY}}
3. `.arkitype/`: {{ARKITYPE_SUMMARY}}
4. `.manage/STATE.md`: the live claim ledger. Who holds which lane, issue, branch and PR right now.
5. `.manage/OWNERS.md`: the path lock map. Which paths belong to which lane. Claim a lane before you edit files in it, and edit only paths your lane owns.

If `.manage/STATE.md` or `.manage/OWNERS.md` does not exist yet, do not invent a claim. Say so in your PR and ask the repository owner which lane to take.

## Branch and PR rules

- Branch from `dev`. Open every PR against `dev`.
- Never push to `main` and never merge into `main`. A maintainer promotes `dev` to `main`.
- Do not merge your own PR.
- Delete nothing (files, branches, issues, data) unless the repository owner tells you to in writing.
- One lane, one branch, one PR. Reference the issue in the PR body (`Fixes #N`).
- {{EXTRA_BRANCH_RULES}}

## Test and verify

Run these before you open or update a PR, and paste the result in the PR body:

```bash
{{TEST_COMMANDS}}
```

{{VERIFY_NOTES}}

## Layout

{{LAYOUT}}

## Conventions

{{CONVENTIONS}}

## Open questions

{{OPEN_QUESTIONS}}
