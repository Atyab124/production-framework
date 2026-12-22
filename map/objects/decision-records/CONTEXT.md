---
type: object
cluster: C14
universe: live
status: stub
entity: docs/adr/
---

# decision-records — shelf contract

`docs/adr/` — 12 Architecture Decision Records, plus the one ghost path the ADR discipline
names.

## Universe

**live.** ADRs are append-only records: an ADR is never edited to reflect a later decision,
it is superseded by a new one. Nothing here is read at runtime.

## What is on it

Twelve records, numbered 001, 002, 003, 006, 010–017. **Five numbers are missing — 004,
005, 007, 008, 009.** Whether they were never written, withdrawn, or renumbered is
unresolved (slice-0 Q-1). Until that is ruled, treat the shelf as *possibly* incomplete:
a gap in the sequence is not evidence a decision was never made.

Two are load-bearing outside their own shelf and are cited by landed cards:
`001-7-gap-decisions` (G1 is the N>=3 citation rule) and `012-phase-state-enforcement`
(the gate of the same name). `002-hook-gating` is the origin of the session-state
mechanism C6 and C8 depend on.

Also filed here: `ghost:docs/IMPLEMENTATION-DECISIONS.md` — named by
`skill:implementation-decision-log`, absent in this repo, live downstream. Do not create it
to satisfy the skill.

## Why no cards

An ADR is already a card-shaped document with its own title, context and decision. A map
card over an ADR would be a summary of a summary. The census line routes; the ADR answers.

## Where the nouns are

Census rows: [`../_index.md`](../_index.md) — the `## Decision records (12)` block and
`ghost:docs/IMPLEMENTATION-DECISIONS.md`.

**Cards deferred; promote via `_index` status.**

## See

- Source: `docs/adr/`
