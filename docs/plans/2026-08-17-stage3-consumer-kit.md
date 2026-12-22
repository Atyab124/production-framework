# Stage 3 — Consumer Kit design locks (/ask elicitation, 2026-08-17)

Status: design LOCKED (zero open ambiguity); build plan next (writing-plans + seven-validation-questions before any builder dispatch)
Parent program: [2026-08-16-icm-adoption.md](2026-08-16-icm-adoption.md) · Citation basis: legs (a)+(b) clean, leg (c) sole documented deviation (see parent addendum)

## Locked decisions (user rulings, rounds 1–2)

| # | Decision | Ruling | Note |
|---|---|---|---|
| 1 | Kit shape | **Full ICM workspace** — every consumer gets map/ + records/ + run folders day one | Past the tiered recommendation; maximal uniformity. Cost flag: heaviest option for small projects — accepted by ruling |
| 2 | Brownfield onboarding | **Full map, slices 0–5** at pull-in | Cost flag: expensive on large repos — accepted; buys day-one change-safety the vision demands |
| 3 | Cycle state | **Run folders** — `runs/<cycle>-<slug>/` stamped from template, phase artifacts as files, status by scan | Rides the 6/6 BINDING files-as-state consensus |
| 4 | Flywheel (leg c) | **Records + export bundle** — origin-tagged record files in consumer; zero-dep export script produces a bundle the user drops into the framework repo | Manual transport; honest about the 1/6 evidence basis; no cross-repo coupling |
| 5 | Install | **Plugin + onboard skill** — marketplace plugin carries machinery; new `onboard` skill stamps the workspace + runs the map audit | No vendored copies; updates via plugin version |
| 6 | Namespacing | **Root shelves** — map/, records/, runs/, docs/PROJECT-PLAN.md at consumer root, identical shape to this repo | Agents walk framework and consumer identically |
| 7 | Consumer map cadence | **Gate slices 0 + 5** — human approves inventory and final re-verify; middle slices autonomous | vs the 6-gate cadence used on the framework itself |
| 8 | TaskScript | **Doesn't exist yet** — born greenfield WITH the kit; first deployment target | Dissolves stage-2 ingestion: no backlog, flywheel forward-only |

## Defaults (vetoable — no explicit ruling)

- **One records schema both sides:** the consumer `records/` shape = the framework's stage-2 FEEDBACK records shape. Defined once, in stage 2, consumed by the kit.
- **Onboard skill name:** `production-framework:onboard` (routes greenfield-stamp vs brownfield-audit by detecting existing code).
- **Greenfield path:** stamp workspace + templates immediately; the map starts as an empty catalog that grows with the code (no slices to run on an empty repo).
- **Export bundle format:** a dated folder of record files + one manifest line each; import on the framework side is `configure-project-gates`-triggering by design (drops into records/, regenerates the FEEDBACK index, mtime fires the re-run).

## Explicitly LATER (unchanged from parent)

- Map-freshness enforcement gate (edit ⇒ touch card) — revisit after the kit's first real deployment.
- Whether the framework's own dev cycles adopt consumer-style run folders — after TaskScript pilot.

## Stage-2 scope after lock #8

Ingestion item CLOSED (moot). Remaining stage-2 work: FEEDBACK.md → records/ + regenerated index; Active-Gates summary generator script; both feeding kit defaults above. PR-class where skill bodies change.

## Build order (next: writing-plans + 7VQ, then dispatch)

1. Records schema + converter + index regenerator (stage 2 — unblocks kit default #1)
2. Gates-summary generator (stage 2, lock #8 of parent program)
3. `onboard` skill: greenfield stamp path + brownfield audit path (slices 0–5, gates 0+5)
4. Run-folder templates + cycle-state migration for consumers
5. Export-bundle script (flywheel)
6. TaskScript greenfield pilot — pull first, then build; acceptance per parent's sketch (cold-agent walk test + gates arm from files alone)

Prerequisite: v2.9.0 retune branch merged (in flight) — the kit must not ship on top of known-misfiring gates.
