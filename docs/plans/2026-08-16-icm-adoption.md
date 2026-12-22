# ICM Adoption Program — production-framework

Date: 2026-08-16 · Status: locked by /ask elicitation; stage 1 slice 0 + stage-3 research dispatching
Ruling sources: AskUserQuestion rounds 1–3 + user vision statement (mid-turn, 2026-08-16)
Method: Interpretable Context Methodology (Van Clief & McDermott, arXiv:2603.16021, MIT)

## Vision (ruling — user's words, distilled)

Production-framework becomes a repo you pull into ANY software project — greenfield (pull first, then build), mid-development, or already built — and it installs the correct context, structured per ICM, such that development quality stops depending on vibes. Failures observed while the framework runs TaskScript development feed back into the framework (records → gates → templates) until the vibe-coding failure classes are ironed out.

## Locked decisions

| # | Decision | Ruling | Source |
|---|---|---|---|
| 1 | Depth | Staged full ICM (map → dedup → consumer kit) | R1 |
| 2 | Map home | `map/` at repo root, one routing row added to CLAUDE.md | R1 |
| 3 | Card grain | Cluster cards (~12–15) + full noun index (stub line per noun) | R1 |
| 4 | Coverage | Everything, including the docs shelves | R1 |
| 5 | Sequencing | Stage-3 research dispatches in parallel with the map build | R2 |
| 6 | Review cadence | Human gate after EVERY map slice (6: inventory, catalog, nouns, verbs, impact index, re-verify) | R2 |
| 7 | FEEDBACK shape | One record file per finding; `docs/FEEDBACK.md` becomes a script-regenerated index at the same path, so mtime-watching hooks keep working unchanged | R2 |
| 8 | Gates dedup | `.framework-state/active-gates.yaml` = sole master; CLAUDE.md `## Active Gates` section regenerated from it by script | R2 |
| 9 | Research roster | 6 lenses: ICM/Van Clief, MetaGPT, CrewAI, BMAD-Method, Anthropic Claude Code conventions, Manus | R3 |
| 10 | Stage-3 scope | Consumer-side ICM context kit: greenfield scaffold + brownfield/mid-dev system-map onboarding + file-carried cycle state inside the consumer repo | Vision statement |

## Stages

- **Stage 1 — System map of this repo (`map/`).** Slices 0–5, human-gated each. Slice-0 inventory dispatched 2026-08-16 → `docs/plans/2026-08-16-icm-slice0-inventory.md`.
- **Stage 2 — Dedup restructure.** FEEDBACK records + generated index; Active Gates summary generated from yaml. Scripts live in `scripts/` (bash, zero-dependency). Requires PR where skill bodies change (regeneration wiring into configure-project-gates). Ingest TaskScript-side findings into the records shelf (location OPEN — see below).
- **Stage 3 — Consumer kit (the product).** Pull-in ICM overlay for consumer projects. Gated on research verdict (N≥3 per binding rule) + the finished map. Gets its own /ask elicitation before build.

## Stage-3 research dispatch

Question: "Do ≥3 enterprise/OSS frameworks ship a pull-in, project-agnostic context scaffold (a folder overlay dropped into a consumer repo) that (a) works greenfield AND brownfield, (b) carries process/cycle state as plain files in the consumer repo, and (c) loops observed failures back into the scaffold?"

Constraints: every roster lens cited or exclusion documented (`researcher-competitor-roster`); every citation carries `last_verified` + `verification_method` (`researcher-citation-freshness`). Output: `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md`.

## Defaults (vetoable — chosen without explicit ruling)

- `map/` entry twins follow the house pointer convention (tiny pointer files; master is `map/CLAUDE.md`) — matches root AGENTS.md/GEMINI.md pointers, hash-verified 2026-08-16.
- Regeneration scripts: `scripts/` top-level, bash, zero-dependency.
- FEEDBACK record filenames keep the existing ID scheme (`f-v41.md`, `friction-38.md`, `note-49.md`).
- Universe labels: dormant gates → live (dormancy noted on card); deprecated skills/commands → leftover; named-but-unwired → ghost.
- Slice-0 output is a proposal doc (no `map/` folder created before its review passes).

## Explicitly LATER

- Map-freshness enforcement gate (edit a skill ⇒ touch its card): decided by stage-3 research outcome.
- Whether the framework's OWN dev cycles also become folder-driven: revisit after stage 3 lands.
- Consumer-kit workspace shape (folder names, numbered stages, map depth in consumer repos): own /ask after research + map complete.

## Open

- TaskScript findings location (repo/path/channel) for stage-2 ingestion — asked 2026-08-16.

## Acceptance sketch (stage 3)

Cold agent in a consumer repo with the framework pulled in: passes the ICM walk test (entry file + one contract + inputs within ~2k–8k tokens; status derivable by scanning files) AND framework gates arm from files alone — no conversational context required.

---

## Addendum — 2026-08-16 (post follow-up research): stage-3 citation basis settled

Leg (a) — one overlay serving new and existing repos — now **clears N≥3**: 4 of 6 lenses primary-verified (AGENTS.md standard, Claude Code, Cursor, GitHub Copilot), 6/6 uncontradicted, verdict survives discarding the two PARTIAL lenses (Windsurf, Cline — vendor docs unreachable, WebSearch-synthesis only). Evidence: docs/research/icm-scaffold-leg-a-followup-2026-08-16.md (supplements, does not modify, the parent doc).

Standing consequences for stage-3 design:
- **Citation-clean:** files-as-state (6/6 BINDING) + instruction-overlay shape (N=4). Build on these without deviation memos.
- **Sole documented deviation:** leg (c), the failure→scaffold write-back loop (1/6, Anthropic-only, half machine-local) — this is the program's differentiator and must be labeled as such, never as industry consensus. Unverified lead for later: Cline's "AI-editable instructions".
- **Design nuance:** greenfield is structurally vacuous for overlay files — no vendor documents it as a distinct scenario; brownfield onboarding (scan-then-generate, per Claude Code /init at N=4 precedent) is where the discriminating evidence lives. The consumer kit's brownfield path is the load-bearing one.
- **Open gap the kit must own:** scan-then-generate-INSTRUCTIONS is precedented; scan-then-generate-PROCESS-STATE is not — carrying cycle state into the consumer repo rides on leg (b)'s files-as-state consensus, not on the overlay precedent.

## Addendum — 2026-08-16: STAGE 1 COMPLETE

map/ landed via slices 0-5, each human-gated: catalog + twins, 16 cluster cards (230+ citations), 14 process cards, 27-row change-impact index, adversarial re-verify (28 claims sampled, 6 refuted and fixed, walk tests 1-6 all PASS). Verification artifact: map/_meta/verification-2026-08-16.md. D-4 ruled: universe set widened with ghost-here/live-downstream. Committed with the four dirty subject files so the map stamps against a clean SHA. Next: stage-3 consumer-kit /ask elicitation; queued retune dev cycle (U-11/U-05/tier + three stale "42" strings + catalog-totals lint); stage-2 ingestion still awaits the TaskScript findings location.

## Addendum — 2026-08-17: stage-3 design LOCKED; stage-2 ingestion dissolved

Stage-3 consumer-kit elicitation complete — 8 locks recorded in docs/plans/2026-08-17-stage3-consumer-kit.md (full ICM workspace, full-map onboarding gated 0+5, run folders, records+export flywheel, plugin+onboard install, root shelves). Lock #8: TaskScript does not exist yet — born greenfield with the kit; the stage-2 "ingest TaskScript findings" item is CLOSED as moot (flywheel forward-only). Stage 2 remaining: records conversion + generator scripts. v2.9.0 retune branch in flight is a kit prerequisite. Skills explain/ask/master-plan/icm-architect added to the repo 2026-08-17 (owner-mandated, 31b83e0) and ship with the plugin into every consumer.
