# production-framework — system map (L0 catalog)

`production-framework` is a Claude Code plugin (fork of Superpowers 5.0.7, MIT (c) Jesse
Vincent) that turns the entry session into a CTO dispatching **12 specialist sub-agents**
through 8 execution cycles. Its enforcement surface is **42 skills**, **47 catalogued
HARD-GATEs**, and **6 wired hooks** that block or warn at Claude Code hook events. This
repo is the framework itself, not a project using it. This file routes; it holds no
content — every fact lives in the subject tree and the cards cite it.

**Universes.** `live` — in force, cite against it. `leftover` — present, not the main path.
`ghost` — named by live code but absent on disk, or self-declared deprecated. Dormant gates
are `live`: dormancy is a config value, not deadness.

**Colliding names.** 47-vs-42 gates, "CTO" is not an agent, six skill names that are also
gate ids, 14 Superpowers twins, and ten more are resolved once in [CONTEXT.md](CONTEXT.md).
Read it before trusting any name in this repo.

## Routing table — 15 clusters

| # | Cluster | Card | What lives there |
|---|---|---|---|
| C1 | entry-and-routing | `objects/entry-and-routing/` | The four root entry/pointer files plus the two long-form orientation docs |
| C2 | plugin-packaging-and-ports | `objects/plugin-packaging-and-ports/` | Install manifests for Claude Code and the Codex / Cursor / OpenCode / Gemini ports |
| C3 | skills-pf-core | `objects/skills-pf-core/` | The 24 PF-original skills + 4 owner-added (2026-08-17) — cto-mode, cycle/tier selection, gates, tenancy, patterns |
| C4 | skills-sp-inherited | `objects/skills-sp-inherited/` | The 14 Superpowers twins, their support files, and the 3 deprecated `commands/` ghosts |
| C5 | agents | `objects/agents/` | The 12 sub-agent system prompts and the 12 agent-design studies that specify them |
| C6 | hooks-runtime | `objects/hooks-runtime/` | The 6 executable hooks, helpers, Windows wrapper, 2 wiring manifests — the enforcement contract |
| C7 | gates | `objects/gates/` | The 47-gate catalog (md + json), the per-project activation yaml, `configure-project-gates` |
| C8 | framework-state | `objects/framework-state/` | `.framework-state/` — the committed gate contract plus the gitignored runtime logs |
| C9 | templates-and-onboarding | `objects/templates-and-onboarding/` | The 5 stamps shipped to consumer projects and the greenfield / brownfield guides |
| C10 | scripts-and-ci | `objects/scripts-and-ci/` | The 6 zero-dependency bash scripts and `.github/` CI, PR and issue templates |
| C11 | tests-and-evals | `objects/tests-and-evals/` | `tests/` (only `tests/hooks/` is CI-wired) and the `evals/` corpora |
| C12 | feedback-flywheel | `objects/feedback-flywheel/` | FEEDBACK, PROJECT-PLAN, cycle-state and the logs the escalation gate reads |
| C13 | research-library | `objects/research-library/` | `docs/research/` — outputs, plus the one binding citation manifest |
| C14 | decision-records | `objects/decision-records/` | `docs/adr/` — 12 ADRs with 5 numbering gaps |
| C15 | working-docs | `objects/working-docs/` | Plans, audits, architecture, case studies, handovers, reconciliation, RELEASE-NOTES |

Cluster folders landed in **slice 2** (11 full cards, 4 stub-only). Every noun also has a
line in [objects/_index.md](objects/_index.md) — the census, with cluster and universe.

## Map files

- [CONTEXT.md](CONTEXT.md) — how to walk this map; the universes; the 14-collision table
- [objects/CONTEXT.md](objects/CONTEXT.md) — the shelf contract for cluster cards
- [objects/_index.md](objects/_index.md) — every noun, one line, `stub | verified | stale`
- [_meta/schema.md](_meta/schema.md) — the closed node types and status vocabulary
- [processes/CONTEXT.md](processes/CONTEXT.md) — the shelf contract for verb cards, and the
  closed set of 13 movements (12 live + 1 ghost-here)
- [_templates/](_templates/) — `object.md`, `process.md`; instantiate by copying
- [effects/CONTEXT.md](effects/CONTEXT.md) — the change-impact index; one row per changeable
  surface, naming the cards to open before you edit it

## Routing — the 13 verbs and the change-impact index

***How does X run*** routes to one process card; [processes/CONTEXT.md](processes/CONTEXT.md)
carries the full table — six hook movements (v01-v06), dispatch (v07), feedback (v08), gate
re-configuration (v09), release (v10), CI (v11), install/sync (v12), and the ghost-here
propose-to-ratify chain (v13). The set is closed. ***What do I open before I change X***
routes to one row of [effects/CONTEXT.md](effects/CONTEXT.md) — a catalog, not a copy: where
a row and a card disagree, the card is what gets fixed.
