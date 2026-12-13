# Issue specs

Implementation-ready specs for GitHub issues on `Anant/arkitype`. A spec turns a short issue into something a person or an agent can pick up and finish without asking what was meant. The [roadmap](../../ROADMAP.md) says which wave each spec belongs to.

## Index

| Spec | Issue | Wave |
|---|---|---|
| [0008-workflow-patterns.md](0008-workflow-patterns.md) | [#8](https://github.com/Anant/arkitype/issues/8) Define workflows that are maintainable as Arkitype | W1-ARK |
| [0009-cargo-manifest-review.md](0009-cargo-manifest-review.md) | [#9](https://github.com/Anant/arkitype/issues/9) Review and learn from Cargo Manifest | W1-ARK |
| [0010-awesome-list.md](0010-awesome-list.md) | [#10](https://github.com/Anant/arkitype/issues/10) Start managing an awesome list | W1-ARK |

## Naming

`NNNN-<slug>.md`, where `NNNN` is the GitHub issue number padded to four digits. One spec per issue.

## Shape of a spec

Every spec has these sections, in this order:

1. **Header**: issue link, wave, status, suggested branch, target branch (`dev`).
2. **Problem**: what the issue asks, in plain words, with the original text quoted.
3. **Context**: what was found while planning (references read, current state of this repo).
4. **Goal / Non-goals**.
5. **Deliverables**: exact file paths that the build PR creates or changes.
6. **Design**: the proposed structure, formats, and examples.
7. **Acceptance criteria**: a checklist, each item true or false.
8. **Tasks**: ordered steps.
9. **Dependencies and coordination**: other issues, parallel sessions, files not to touch.
10. **Open questions**: what the issue owner must decide, with a default the builder uses if no answer arrives.

## Rules for build PRs

- Branch from `dev`; open the PR against `dev`. Never push to or merge into `main`.
- Stay inside the spec's deliverables. If a change outside them is needed, note it in the PR and open a follow-up issue instead.
- When describing Arkitype's origin: it originated in Rahul Singh's repository and now lives at Anant.
