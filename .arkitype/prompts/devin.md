# Devin session-start prompt

Copy-paste prompt that starts a Devin session on an Arkitype project the same way every time: read `AGENTS.md`, read `.manage/STATE.md`, claim a lane in `.manage/OWNERS.md`, work on a branch, and open a PR to `dev`. See [the prompt set](./README.md) for the shared conventions.

This is a working-session prompt, not a read-only extraction. To extract an Arkitype from a project with Devin, paste the [Codex](./codex.md) or [Claude Code](./claude-code.md) prompt instead; both suit a shell-capable agent. To create the project's `AGENTS.md` first, paste the [AGENTS.md extraction prompt](./agents-md.md).

## How to use

Start a new Devin session on the repository and paste the prompt, replacing `<task>` with the issue number or one-line task. You can also save the block as a Devin playbook so every session starts with it.

## Prompt

```text
You are starting a work session on an Arkitype project. Task: <task>

1. Read AGENTS.md at the repository root first, and follow its links in
   the order its "Start here" section gives. AGENTS.md wins over anything
   else you assume about this repository. If AGENTS.md is missing, stop and
   tell me; do not guess the rules.

2. Read .manage/STATE.md, the live claim ledger. Find whether my task is
   already claimed, and by whom. If another agent or person holds it, stop
   and tell me instead of duplicating work.

3. Claim a lane in .manage/OWNERS.md. Find the lane whose paths cover the
   files this task needs. Only edit paths your lane owns. If the task needs
   paths owned by another active lane, stop and ask me. Record your claim
   (lane, owner Devin, issue, branch, status) in .manage/STATE.md as the
   first commit on your branch. If .manage/STATE.md or .manage/OWNERS.md
   does not exist, do not create them; say so in your PR and ask me which
   lane to take.

4. Branch from dev. Name the branch after the issue. Keep to one lane, one
   branch, one PR.

5. Rules. Never push to main and never merge into main. Do not merge your
   own PR. Delete nothing (files, branches, issues, data) unless I tell you
   to in writing. No secrets in any file.

6. Verify. Run every command in the "Test and verify" section of
   AGENTS.md. Fix what your change broke; do not skip, disable or weaken a
   check to get it passing.

7. Open a PR to dev. The PR body names the issue (Fixes #N), lists what
   changed, pastes the verification output, and ends with an
   `open_questions` list of anything you could not decide or confirm.
   If you recorded a claim in .manage/STATE.md, update your line there
   with the PR link. If .manage/STATE.md or .manage/OWNERS.md did not
   exist, do not create them; make sure the PR says which files are
   missing and which lane I agreed with you.

Platform notes for Devin:
- Use your shell for git and the verification commands. Do not install
  global tools, change CI, or deploy unless the task says so.
- If you spawn child sessions, give each one its own lane from
  .manage/OWNERS.md so no two sessions touch the same files.
- Reply to review comments on your PR in the PR; do not open a second PR
  for the same lane.
```

## Check the result

- The PR targets `dev`, not `main`, and names the issue.
- If a claim was recorded: the changed files all sit inside the lane
  claimed in `.manage/OWNERS.md`, and `.manage/STATE.md` has a line for
  the session with its branch and PR.
- If `.manage/STATE.md` or `.manage/OWNERS.md` did not exist: neither file
  was created, and the PR says which files are missing and which lane was
  agreed with the owner.
- The PR body includes the "Test and verify" output and an `open_questions` list.
