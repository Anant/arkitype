# One-page Arkitypes

A one-page Arkitype describes a whole working system in plain English, between about 150 and 650 words. Paste it into any assistant that can follow instructions and call tools, or point the assistant at the raw markdown URL, and it can build the system with the tools it already has.

A one-page Arkitype does not have to generate new software. Notion, Todoist, Linkwarden and similar services can be the database, the process manager and the knowledge base. A Claude dashboard or a small HTML page can be the interface, reading those services through a thin shim. New code is only written when a layer actually needs it.

Every page uses the same sections, so they are easy to teach, compare and extend:

| Section | Holds |
| --- | --- |
| 00 Seed | Purpose, users and the rules the system must keep |
| 01 Infrastructure | Where it lives: SaaS accounts or hosted open source |
| 02 Data | Databases, fields and allowed values |
| 03 Software | Processes, who runs each step, and which status it moves |
| 04 Interface | Views, dashboards, forms or a small HTML page |
| Connections | Which service is the source of truth for what |
| Generations | How the seed grows, one layer at a time |

Start from [TEMPLATE.md](./TEMPLATE.md).

## Examples

| Page | Words | Tools | Shows |
| --- | --- | --- | --- |
| [reading-list.md](./reading-list.md) | ~140 | Notion | The smallest useful seed: one database, two processes |
| [notion-collector.md](./notion-collector.md) | ~270 | Notion, web | A staged pipeline with a human review gate; the full prompt is [`.arkitype/NotionCollector.md`](../../.arkitype/NotionCollector.md) |
| [weekly-review.md](./weekly-review.md) | ~410 | Todoist, Notion | Two SaaS tools connected, each the source of truth for one thing |
| [link-library.md](./link-library.md) | ~650 | Linkwarden, Notion, Todoist, a shim | Hosted open source, a read-only dashboard, and a seed that moves hosts |

## How to use one

1. Copy the page into a fresh chat with the connectors it names.
2. Ask the assistant to build Generation 1 only, and to list any missing tools before it starts.
3. Use it for a while. Edit the page, not the built system, when you want to change it.
4. Ask for the next generation when Generation 1 is in use.

See [`.knowledge/arkitype.seed.md`](../../.knowledge/arkitype.seed.md) for why the format works this way.
