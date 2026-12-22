---
type: object
cluster: C15
universe: live
status: stub
entity: docs/
---

# working-docs — shelf contract

The by-cycle output shelves: `docs/plans/`, `docs/audits/`, `docs/architecture/`,
`docs/case-studies/`, `docs/handovers/`, `docs/reconciliation/`, `docs/superpowers/`, and
root `RELEASE-NOTES.md`.

## Universe

**live and accumulating**, except `docs/superpowers/` — 8 PF-side plan and design documents
*about* SP-inherited features, frozen at the fork commit `8ee47f0` (2026-04-30), marked
**leftover · fork-frozen** by slice-0 ruling. It is **not** a vendored copy of Superpowers
5.0.7 (C-14); the name misleads and the contents are PF's own.

## What is on it

- `docs/plans/` (11) — including the ICM slice-0 inventory this map was built from.
- `docs/audits/` (5), `docs/architecture/` (2), `docs/case-studies/` (1).
- `docs/handovers/` (1) and `docs/reconciliation/` (2) — thin against the skills and the
  gate that name them (slice-0 Q-6, open: shelves abandoned, or output landing elsewhere?).
  One reconciliation doc, `2026-08-16-icm-day1.md`, is current; the other is from 2026-04-30.
  This matters at runtime in one direction only: `hooks/subagent-stop:138` globs
  `docs/reconciliation/<wave-id>*.md` to clear a flagged parallel wave, so a *missing* file
  here can hold a session — but the hook checks existence, never contents.
- `RELEASE-NOTES.md` — 116 KB, the largest file in the repo; the per-version narrative.
- `ghost:docs/specs/` — named by `agents/researcher.md:46`, absent here, live downstream.

## Why no cards

These are dated, one-shot records. Their filenames carry the date and subject, and a card
per document would age faster than the documents do. The one exception already handled
elsewhere: `docs/reconciliation/` appears in the C6 card because a hook reads its
existence.

## Where the nouns are

Census rows: [`../_index.md`](../_index.md) — the `## docs/ shelves (11)` block,
`shelf:docs/superpowers (8)` under fork-frozen, and `ghost:docs/specs/`.

**Cards deferred; promote via `_index` status.**

## See

- Source: `docs/plans/`, `docs/audits/`, `docs/architecture/`, `docs/case-studies/`, `docs/handovers/`, `docs/reconciliation/`, `docs/superpowers/`, `RELEASE-NOTES.md`
