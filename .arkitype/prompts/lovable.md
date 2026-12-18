# Lovable bootstrap prompt

Copy-paste prompt that asks Lovable to reverse-engineer an existing project into an Arkitype file set without changing the project. See [the prompt set](./README.md) for the shared conventions.

## How to use

Paste it into the Lovable chat for the project you want to extract. If your workspace offers a chat-only or planning mode, start there to read the code, then switch to edit mode only when you are ready for it to write the arkitype files.

## Prompt

```text
You are extracting an Arkitype from this project. Arkitype is a five-file
specification method that lets another AI agent regenerate a system from
documents alone: https://github.com/Anant/arkitype

1. Method. Read the extraction method before you start:
   https://raw.githubusercontent.com/Anant/arkitype/main/.arkitype/README.md
   If you cannot open links, stop and ask me to paste that file into the chat.
   Follow its Phase 0 (capability self-assessment), Phase 1 (exploration),
   Phase 2 (output) and its Rules. Where the method conflicts with this
   prompt, this prompt takes precedence:
   - Read every `.arkitype/` path in the method as relative to the output
     folder chosen in step 2 (`.arkitype/` or `arkitype/`), including the
     Phase 0 draft of agent.local.md.
   - Do not save screenshots or any other file beyond the six in step 4,
     even if you can capture them. Record the resulting verification gap
     (no visual reference for 04-interface.md) in agent.local.md.

2. Output folder. Write every file into `.arkitype/` at the project root.
   If this platform cannot create or show a folder whose name starts with a
   dot, use `arkitype/` instead and record that choice in agent.local.md.
   Put all six files in the same folder.

3. Read-only guardrail. This is a read-only extraction. Only add or update
   files inside the arkitype output folder. Do not modify application source
   code, dependencies or lockfiles, environment or deploy configuration,
   database schema or data, or any other existing file. Do not install
   packages, run migrations, publish or deploy. The only exception is a
   change I explicitly ask for in this chat. If something looks broken,
   write it down in the arkitype files instead of fixing it.

4. Files. Create exactly these six files, in this layer order:
   - 00-arkitype.md       identity and site profile
   - 01-infrastructure.md runtime, hosting, environment variable names
   - 02-database.md       schema, access rules, seed data
   - 03-software.md       server logic, integrations, jobs, toggles
   - 04-interface.md      pages, components, design system
   - agent.local.md       your capability record: what you could and
                          could not do, and how you compensated
   No secrets: environment variable names and shapes only.

5. Open questions and confidence. End agent.local.md, and your final reply
   to me, with an `open_questions` list (what you could not decide or
   verify) and a `confidence` rating (high, medium or low) for each of
   00-04, with a one-line reason for each rating.

Platform notes for Lovable:
- You work through chat edits and cannot run a shell or the dev server.
  Derive behavior from the source files and record that in agent.local.md.
- If the project uses Supabase, read the schema from supabase/migrations and
  the generated types. Do not run migrations or change Supabase tables,
  policies, functions or secrets.
- Do not touch the app's code, styles, package.json or the published site
  while writing the arkitype files.
```

## Check the result

- Open the change history (or the connected GitHub repo) and confirm the only new or changed files are in the arkitype output folder. Revert anything else.
- The output folder holds `00-arkitype.md` through `04-interface.md` plus `agent.local.md`.
- `agent.local.md` ends with `open_questions` and a `confidence` rating for each of 00-04.
