# Bootstrap prompts

Copy-paste prompts that ask an AI builder to reverse-engineer an existing project into an Arkitype file set, without changing the project. Each prompt points the agent at the extraction method in [`.arkitype/README.md`](../README.md) and adds what a one-shot paste needs: the output folder, a read-only guardrail, the file list, and a closing set of open questions with confidence ratings.

| Platform | Prompt |
|---|---|
| Lovable | [lovable.md](./lovable.md) |
| Cursor | [cursor.md](./cursor.md) |
| Claude Code | [claude-code.md](./claude-code.md) |
| Codex | [codex.md](./codex.md) |
| Replit | [replit.md](./replit.md) |
| Bolt | [bolt.md](./bolt.md) |

## Agent starting point

Two more prompts set up and use the shared agent starting point, the root [`AGENTS.md`](../../AGENTS.md) built from the [starter template](../AGENTS.template.md). They are not platform variants of the extraction prompt, so they do not share its core text.

| Prompt | What it does |
|---|---|
| [agents-md.md](./agents-md.md) | Reads an existing repository and fills in `AGENTS.md` (commands, layout, conventions), read-only, with anything unconfirmed listed as open questions. Works in any agent. |
| [devin.md](./devin.md) | Starts a Devin work session: read `AGENTS.md`, then `.manage/STATE.md`, claim a lane in `.manage/OWNERS.md`, branch from `dev`, open a PR to `dev`. |

## How to use

1. Open the project you want to extract in the platform.
2. Copy the whole `text` block from that platform's file and paste it as one message.
3. When the agent finishes, follow the file's "Check the result" list: only the arkitype output folder should have changed.

## Shared conventions

Every prompt uses the same core text; only the "Platform notes" at the end of each block differ.

- **Method:** the agent reads [`.arkitype/README.md`](../README.md) (Phase 0 capability self-assessment, Phase 1 exploration, Phase 2 output, Rules). If it cannot open links, it asks you to paste that file. Where the method conflicts with the prompt, the prompt wins: method paths are read relative to the chosen output folder, and screenshots are skipped so the six-file cap holds, with the gap recorded in `agent.local.md`.
- **Output folder:** `.arkitype/` at the project root. Fallback `arkitype/` only when the platform cannot create or show dot-folders, recorded in `agent.local.md`.
- **Read-only guardrail:** the agent only adds or updates files inside the output folder. It does not modify application source, dependencies, environment or deploy configuration, or data, and does not install, migrate or deploy, unless you explicitly ask in the chat.
- **Layers:** `00-arkitype.md`, `01-infrastructure.md`, `02-database.md`, `03-software.md`, `04-interface.md`, plus `agent.local.md`.
- **Closing:** `agent.local.md` and the agent's final reply end with `open_questions` and a `confidence` rating (high, medium or low) for each of 00-04.

If you have the Arkitype Claude Code plugin installed, `/arkitype:extract` runs the same method; the [Claude Code prompt](./claude-code.md) adds the guardrail and closing questions on top.

## Related

- [Anant/arkitype#14](https://github.com/Anant/arkitype/issues/14) adds `.arkitype/NotionCollector.md`, a copy-paste prompt for collecting into Notion. Keep the two in the same style: one pasteable block, plain-language constraints up front, and an explicit list of what the agent produces.

## Editing these prompts

Keep the core text identical across all six files and change only the "Platform notes" section. Run the check before committing:

```bash
bash .arkitype/prompts/validate.sh
```

It fails if a prompt is missing the method link, the folder convention, the guardrail, any of the six files, or the closing questions, or if the core text differs between platforms. It also checks that `agents-md.md` and `devin.md` each have one copy-paste block with their required steps (and, for Devin, in the order `AGENTS.md` → `STATE.md` → `OWNERS.md` → PR to `dev`), that the template and the root `AGENTS.md` have the six required sections and the branch rules, and that every relative link in the root `AGENTS.md` resolves.
