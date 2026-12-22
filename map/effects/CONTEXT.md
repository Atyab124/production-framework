# effects/ — the change-impact index

**Reads:** the path you are about to edit. **Does:** names the card that already carries
that change's first-order waterfall. **Writes:** nothing — this shelf routes, it does not
explain. **Human checks:** that every row's cards still exist and still say what the row
claims they say.

This is a **catalog, not a copy**. Every `Hits` / `Does not hit` in this map lives on exactly
one card; the rows below point at it and never restate it. If a row and a card disagree,
**the card is fixed** — and if a card and the subject tree disagree, the file wins and the
card goes `stale` ([../CONTEXT.md](../CONTEXT.md)).

## How to use it

Find the file you are about to change in the left column, open the cluster card plus the one
movement whose label matches what you are touching, and stop. **A row that needs three cards
read end to end is a wrong row** — report it rather than reading wider. If your file is not a
row here, it is a record on an accumulating shelf: find its line in
[../objects/_index.md](../objects/_index.md).

`C<N>` links are cluster cards — the 15-row table is in [../CLAUDE.md](../CLAUDE.md).
`v<NN>` links are process cards — the 13-row table is in
[../processes/CONTEXT.md](../processes/CONTEXT.md). **Commonly missed** names a trap a card
already documents and says which section carries it; it is a pointer, not the trap itself.

## Enforcement surfaces — the only files that can stop a tool call

| If you are changing | Open first | Movements that touch it | Commonly missed |
|---|---|---|---|
| A hook body — `hooks/<event>` | [C6 hooks], [C8 state] | one per event: [v01] session-start · [v02] user-prompt-submit · [v03] pre-tool-use · [v04] subagent-stop · [v05] post-tool-use · [v06] stop | A `deny()` string is an interface — agents read it, and the Stop digest groups by gate id ([v03] *Hits*) |
| `hooks/hooks.json`, or `hooks/run-hook.cmd` | [C6 hooks] | all six, [v01]–[v06] | `hooks-cursor.json` wires 1 of the 6 events and no CI step reads it; the wrapper exits silently when it finds no bash ([C6 hooks] *Shape*, C-8) |
| `hooks/v2-6-helpers.sh` | [C6 hooks] | [v03] write-scope + Gate A · [v04] output ledger · [v05] Gate B | One file, three events: editing Gate B leaves Gate A untouched ([v05] *Does not hit*) |
| `docs/catalog/hard-gates.md` + `hard-gates.json` | [C7 gates] | [v09] reads it · [v03] implements a subset | The `.md` is prose and the `.json` is generated-and-authoritative; the lint checks only the floor count of 12, so 47-vs-42 survives CI ([C7 gates] *Why this shape*, C-1) |
| `.framework-state/active-gates.yaml` | [C7 gates], [C8 state] | [v03] sole reader · [v09] sole writer | It never enumerates the 10 dormant stack gates — the catalog does ([C7 gates] *Why this shape*, C-2) |
| `.framework-state/` runtime logs, `PF_GATES_DISABLED`, `v2-6-disabled` | [C8 state] | written by [v03] [v04] [v06]; seeded by [v01] | Zero bytes is a live reading, not dead wiring ([C8 state] *Why this shape*) |

## Instruction surfaces — read by an agent, enforced by nothing here

| If you are changing | Open first | Movements that touch it | Commonly missed |
|---|---|---|---|
| A PF-core skill — `skills/<name>/SKILL.md` | [C3 skills-pf] | [v07] for the cto-mode → cycle → tier chain · [v13] for `proposing-patterns` / `ratify-pattern` | Six skill names are also gate ids and share no mechanism — editing the skill does not move the gate ([C3 skills-pf] *Does not hit*, C-9) |
| `skills/using-production-framework/SKILL.md` | [C1 entry] | [v01] — it is injected whole into every session | The path is hardcoded and a read failure degrades to an error string in context rather than an exit ([v01] *Hits*) |
| `skills/configure-project-gates/SKILL.md` | [C7 gates] | [v09] — the skill *is* the movement | Filed under C7, not C3: it owns the activation verb and writes two outputs ([C3 skills-pf] *Shape*) |
| A Superpowers twin, or `commands/*` | [C4 skills-sp] | none — no movement in this repo executes a twin | Four of the 14 fail the map's own `leftover` test, and "which twin fired?" is not answerable from the name ([C4 skills-sp] *Universe*, C-4, C-10) |
| `agents/<role>.md` | [C5 agents] | [v07] dispatch · [v04] the output contract | The agent file cannot widen or narrow write scope — `output_files:` and `scope_write:` are declared per dispatch ([C5 agents] *Does not hit*) |
| Root `CLAUDE.md`, the `## Active Gates` section | [C7 gates], [C1 entry] | [v09] writes it · [v01] warns when it is missing | The prose is a generated summary and inert at runtime — but its *absence* trips the first freshness check ([C1 entry] *Does not hit*; [v01] step 3) |
| Root `CLAUDE.md` elsewhere, `AGENTS.md`, `GEMINI.md`, `README.md` | [C1 entry] | [v10] for the `## Versioning` rules | `GEMINI.md` bootstraps a different identity from the same tree and never reaches the Claude hook ([v01] *Does not hit*, C-5, C-6) |

## Factory surfaces — what ships out, and what checks it

| If you are changing | Open first | Movements that touch it | Commonly missed |
|---|---|---|---|
| A stamp under `templates/` | [C9 templates] | [v09] STACK-PATTERNS is re-run trigger 4 · [v13] both pattern stamps · [v05] the `supabase_branching` declaration | Stamps are not live links — there is no re-stamp mechanism ([C9 templates] *Does not hit*) — and the re-run trigger names a path that does not exist here ([C9 templates] *Known drift*) |
| A script under `scripts/` | [C10 scripts+ci] | [v11] `structural-check.sh` · [v10] `bump-version.sh` · [v01] `framework-state-init.sh` · [v12] `sync-to-codex-plugin.sh` · [v13] `structural-check.sh` again, as the G1–G6 runner | A new `check_*` function that is never appended to the `CHECKS` array never runs ([v11] *Hits*) |
| `.github/workflows/ci.yml` | [C10 scripts+ci], [C11 tests] | [v11] | Hook files and test files are both listed by name, never globbed ([C11 tests] *What actually runs*) |
| A file under `tests/` or `evals/` | [C11 tests] | [v11] | Only `tests/hooks/` runs, and only the four suites `ci.yml` names; `evals/` has one runner and no workflow calls it ([C11 tests]; [v11] *Does not hit*) |
| `.claude-plugin/*.json`, `package.json`, `gemini-extension.json`, a port manifest, or any version bump | [C2 packaging] | [v10] bump · [v11] parity step · [v12] install | `.version-bump.json` declares six version-carrying files; CI compares two, so a drifted port version passes ([v10] *Why this shape*) |

## Record surfaces — where mtime and existence are load-bearing, not content

| If you are changing | Open first | Movements that touch it | Commonly missed |
|---|---|---|---|
| `docs/FEEDBACK.md` — its **path**, or the shape of what watches it | [C12 flywheel] | [v08] the sink and its three consumers — then [v06] escalation window, [v01] staleness warning or [v09] re-run trigger, only for one consumer's detail | Three independent watchers key on the **mtime of a literal path**: the format is free, the path is not, and a move breaks all three silently ([v08] *Hits*, C-13) |
| `docs/PROJECT-PLAN.md`, `docs/cycle-state.md` | [C12 flywheel] | [v07] reads cycle-state for open handovers | The structural check demands an incident row in PROJECT-PLAN and only there — writing FEEDBACK never satisfies it ([v08] *Does not hit*) |
| `docs/reconciliation/<wave-id>*.md` | [C15 working-docs] | [v04] | A hook globs this path for **existence** and never reads contents, so a missing file can hold a session ([C15 working-docs] *What is on it*) |
| A document on an accumulating shelf — `docs/research/`, `docs/adr/`, `docs/plans/`, `docs/audits/`, `docs/architecture/`, `docs/handovers/` | [C13 research], [C14 adr], [C15 working-docs] | none — no hook reads any of them | One document on these shelves is binding and PR-gated while the rest ship direct: the [manifest card] |

## The map itself

| If you are changing | Open first | Movements that touch it | Commonly missed |
|---|---|---|---|
| A cluster card — `objects/<cluster>/CONTEXT.md` | [../objects/CONTEXT.md](../objects/CONTEXT.md) | none | A card is not a spec: when it disagrees with the subject tree the file wins and the card is marked `stale`, never the reverse ([../CONTEXT.md](../CONTEXT.md)) |
| A process card — `processes/v<NN>-*.md` | [../processes/CONTEXT.md](../processes/CONTEXT.md) | none | The verb set is closed at 13 — a skill that *describes* a workflow is a noun until some file executes it on a trigger |
| The census — `objects/_index.md` | [../objects/CONTEXT.md](../objects/CONTEXT.md) | none | Later slices promote stubs; they never add nouns. Shelf counts are a dated snapshot and drift by design |
| `CLAUDE.md`, `CONTEXT.md`, `_meta/schema.md`, `_templates/` | [../CONTEXT.md](../CONTEXT.md), [../_meta/schema.md](../_meta/schema.md) | none | Node types and the status vocabulary are closed sets — a new one is a schema change, not a card decision; `_templates/` is copied verbatim from the shipped assets and is never hand-edited (schema.md *Reconciliation*). `AGENTS.md` and `routing.md` here are 9-byte pointers, so editing the catalog needs no twin regeneration |
| This file | the card you disagree with | none | The method's rule, and the only one this shelf adds: index and card disagree → **fix the card** |

Rows stamped 2026-08-16 against commit `f6866c6` — the same commit every card carries. A row
whose cards have since moved is `stale` in the same sense a card is: re-verify before trusting it.

[C1 entry]: ../objects/entry-and-routing/CONTEXT.md
[C2 packaging]: ../objects/plugin-packaging-and-ports/CONTEXT.md
[C3 skills-pf]: ../objects/skills-pf-core/CONTEXT.md
[C4 skills-sp]: ../objects/skills-sp-inherited/CONTEXT.md
[C5 agents]: ../objects/agents/CONTEXT.md
[C6 hooks]: ../objects/hooks-runtime/CONTEXT.md
[C7 gates]: ../objects/gates/CONTEXT.md
[C8 state]: ../objects/framework-state/CONTEXT.md
[C9 templates]: ../objects/templates-and-onboarding/CONTEXT.md
[C10 scripts+ci]: ../objects/scripts-and-ci/CONTEXT.md
[C11 tests]: ../objects/tests-and-evals/CONTEXT.md
[C12 flywheel]: ../objects/feedback-flywheel/CONTEXT.md
[C13 research]: ../objects/research-library/CONTEXT.md
[C14 adr]: ../objects/decision-records/CONTEXT.md
[C15 working-docs]: ../objects/working-docs/CONTEXT.md
[manifest card]: ../objects/research-library/sp-anthropic-citation-manifest.md
[v01]: ../processes/v01-bootstrap-injection.md
[v02]: ../processes/v02-prompt-classification.md
[v03]: ../processes/v03-gate-enforcement-pretool.md
[v04]: ../processes/v04-output-verification-subagentstop.md
[v05]: ../processes/v05-migration-dry-apply.md
[v06]: ../processes/v06-stop-digest-escalation.md
[v07]: ../processes/v07-subagent-dispatch.md
[v08]: ../processes/v08-feedback-ingestion.md
[v09]: ../processes/v09-gate-reconfiguration.md
[v10]: ../processes/v10-release-version-bump.md
[v11]: ../processes/v11-ci-verification.md
[v12]: ../processes/v12-plugin-install-host-sync.md
[v13]: ../processes/v13-pattern-propose-ratify.md
