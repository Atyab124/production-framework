---
type: process
cluster: C3
universe: ghost-here / live-downstream
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [skill:proposing-patterns, skill:ratify-pattern, template:pattern-proposal.template.md, template:revert-pattern.template.sh, script:structural-check.sh]
produces: [ghost:docs/pattern-proposals/, ghost:docs/STACK-PATTERNS.md - both absent in this repo]
---

# v13 — Pattern propose to ratify

**Ghost-here / live-downstream.** A repeated failure becomes a proposal, six mechanical
gates run, a human approves, and the pattern merges into the project's registry — in a
consumer project. Neither target path exists in this repo.

## Input → Movement → Output

**Input:** either three or more clustered incidents with distinct root-cause hashes (Path A)
or a BINDING enterprise-research finding at N/N with N>=5 that passed a use-case-fit check
(Path B). **Movement:** `proposing-patterns` drafts a STRAWMAN proposal file;
`ratify-pattern` runs six gates, presents the diff, and takes one of four dispositions.
**Output:** on approval, a new row in `STACK-PATTERNS.md` and the proposal archived.

## Why this is a ghost here, not dead wiring

**Both skills are live and both target paths are absent.** `docs/pattern-proposals/` and
`docs/STACK-PATTERNS.md` are named by live skill bodies but do not exist in this repo — they
are two of the four ghost-here / live-downstream paths recorded in
[../CONTEXT.md](../CONTEXT.md). This repo is the meta-project; the registry instantiates in
consumer projects.

What *does* exist here is the factory side: `templates/STACK-PATTERNS.template.md` and
`templates/pattern-proposal.template.md` are the stamps shipped out (collision C-11). A
session that confuses the stamp for the instance will edit the wrong file and change every
future consumer project instead of one.

**Do not create these paths to satisfy the skills, and do not delete the skills that name
them.** Slice 0 deliberately excluded this verb from the V1-V12 inventory for that reason and
ruled it should be carded once, marked as it is here.

## Steps

1. **Ingest, two paths.** Path A — the post-mortem agent has clustered >=3 incidents with
   distinct `root_cause_hash` values. Path B — `enterprise-research-first` returned BINDING at
   N/N, N>=5, and the use-case-fit check passed (`skills/proposing-patterns/SKILL.md:3`).
2. **Bloat cap.** Count rows matching `^\| (AP|BP|PP)-\d+ \|` in `STACK-PATTERNS.md`; if
   `count + 1` exceeds the cap (default 20, parameterized per project), return
   `DONE_WITH_CONCERNS` and do not draft (`:78`).
3. **Draft the proposal** to `docs/pattern-proposals/{date}-{id}.md` with the STRAWMAN prefix.
   This skill never writes `STACK-PATTERNS.md` directly (`:10`, `:22`).
4. **Revert stub** for state-mutating patterns: copy `templates/revert-pattern.template.sh` to
   `docs/pattern-proposals/revert-{id}.sh` and fill in rollback, idempotency and a
   clean-branch test (`:103`).
5. **Precondition for ratification:** a proposal file exists with `state: proposed`
   (`skills/ratify-pattern/SKILL.md:21`), read and parsed at `:31`.
6. **Six gates, all must pass** (`:40-52`) — G1 bloat cap (`:46`), G2 duplicate-incident hash,
   G3, G4 ratification traceability (`:50`), G5, G6 fixture gate (`:52`), run via
   `scripts/structural-check.sh` (`:42`). G1 and G2 are PF-original with no enterprise analog,
   kept with explicit failure-mode rationales rather than invented citations (`:15`, `:54`).
7. **Human disposition, four options** — approve, reject, edit, postpone. On approval: merge
   the row into `STACK-PATTERNS.md`, strip `[STRAWMAN]`, set `state: ratified`, move the
   proposal to `docs/pattern-proposals/archive/`. **No gate is ever bypassed** (`:8`).

## If you change this

- **Hits:** editing either skill body changes what every consumer project's ratification does,
  with nothing in this repo to catch a regression — no fixture, no test, no CI step exercises
  this path here. Changing the gate list at `skills/ratify-pattern/SKILL.md:40-52` changes what
  blocks an approval. Changing `scripts/structural-check.sh` hits G1-G6, since that script is
  the gate runner (`:42`) — and it is CI-wired for its *other* checks, so a break surfaces in
  [v11](v11-ci-verification.md) rather than here.
- **Does not hit:** **`templates/STACK-PATTERNS.template.md`.** That is the obvious wrong next
  noun — ratification writes the *instance* in a consumer project and never the stamp in this
  repo (collision C-11). Editing the template changes what future projects start with, not what
  any ratification does. Nor does this hit `docs/PROJECT-PLAN.md`: Path A reads the incident
  table but ratification never writes back to it.

## Surfaces

| Surface | Role |
|---|---|
| Consumer projects | the only place this movement completes |
| The post-mortem agent (C5) | Path A ingest — clustered incidents |
| `enterprise-research-first` (C3) | Path B ingest — BINDING findings |
| Humans | the only approver; four dispositions, no bypass |
| `templates/` (C9) | ships both stamps; never the target |

## See

- Objects: [skills-pf-core (C3)](../objects/skills-pf-core/CONTEXT.md) ·
  [templates-and-onboarding (C9)](../objects/templates-and-onboarding/CONTEXT.md) ·
  [agents (C5)](../objects/agents/CONTEXT.md) ·
  [decision-records (C14)](../objects/decision-records/CONTEXT.md)
- Source: `skills/proposing-patterns/SKILL.md` (154 lines),
  `skills/ratify-pattern/SKILL.md` (168 lines); ADR-003 for the two ingest paths
