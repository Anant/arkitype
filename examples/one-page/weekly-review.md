# Weekly Review (one-page Arkitype)

> Paste into any assistant with Todoist and Notion access and ask it to build this. If either connector is missing, say which and stop.

## 00 Seed
A small team's weekly operating rhythm. Todoist holds what needs doing. Notion holds what we decided and learned. Every Friday the team reviews the week in one page. People close tasks; the assistant only proposes.

## 01 Infrastructure
- Todoist: one shared project per team, named `<Team> Ops`.
- Notion: one teamspace page named `<Team> Reviews`.
- No servers. Everything runs on the two SaaS accounts the team already has.

## 02 Data
Todoist project `<Team> Ops`:
- Sections: Inbox, This Week, Waiting, Done.
- Labels: `decision`, `blocker`, `follow-up`.
- Each task has an assignee and, where it matters, a due date.

Notion database `Reviews`, one row per week:
- Week (title, `YYYY.MM.DD` of the Friday), Status (Draft, Final), Wins (text), Blockers (text), Decisions (text), Next week (text).

Notion database `Decisions`:
- Decision (title), Date, Owner (person), Context (text), Source task (URL to the Todoist task).

## 03 Software
- Capture (any time): new requests go to Inbox. Nothing is assigned until triage.
- Triage (Monday): the assistant proposes a section, assignee and due date for each Inbox task. A person accepts.
- Draft review (Friday morning): the assistant reads tasks completed this week, open `blocker` tasks and tasks labeled `decision`, and writes a `Reviews` row with Status = Draft.
- Decisions: each completed `decision` task becomes a `Decisions` row linked back to the task.
- Final (Friday meeting): the team edits the draft and a person sets Status = Final. The assistant never sets Final.
- Follow-ups: items in Next week become Todoist tasks in This Week, labeled `follow-up`.

## 04 Interface
- Todoist board view by section for daily work.
- Notion `Reviews` table, newest first; a gallery of Final reviews for the quarter.
- Notion `Decisions` table filtered to the last 90 days.

## Connections
Todoist is the source of truth for work; Notion is the source of truth for decisions and history. Links always point from Notion to the Todoist task, never the reverse.

## Generations
- Gen 1: this page, two SaaS tools, run by hand with an assistant.
- Gen 2: a scheduled assistant drafts the review every Friday at 8:00.
- Gen 3: a one-page HTML dashboard showing open blockers and recent decisions, reading both APIs through a small shim.
