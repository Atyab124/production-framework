---
type: object
cluster: C11
universe: live
status: stub
entity: tests/
---

# tests-and-evals — shelf contract

`tests/` (52 files across 8 directories) and `evals/` (3 corpora) — the verification shelf.

## Universe

**Split.** `tests/hooks/` (4 files, last touched `f6866c6`) is **live** and the only
directory CI runs. The other seven test directories — 48 files across `brainstorm-server`,
`claude-code`, `codex-plugin-sync`, `explicit-skill-requests`, `opencode`,
`skill-triggering`, `subagent-driven-dev` — are **leftover · fork-frozen**, all last
touched at the fork commit `8ee47f0` (2026-04-30). Ruled at the slice-0 gate: kept,
untouched, not archived. Do not propose moves.

`evals/` is live: `regression` (last touched 2026-05-09), `triggering` (`bfe9d06`,
2026-05-17), `verification-root-cause` (fork commit, carries the only runner, `run.sh`).

## What actually runs

Four files, named individually — not globbed — at
`.github/workflows/ci.yml:32-35`: `scope-parsing.test.sh`,
`correlation-and-scope.test.sh`, `v2-7-fixes.test.sh`, `feedback-loop-escalation.test.sh`.
A new file dropped into `tests/hooks/` is **not** picked up until `ci.yml` names it. That
is the single most useful fact on this shelf.

## Why no cards

The live half is four files that C6 and C10 already cite by path; the leftover half is
frozen by ruling. Neither needs a card to answer *what is X*.

## Where the nouns are

Census rows: [`../_index.md`](../_index.md) — `shelf:tests/hooks (4)`,
`shelf:evals/regression (8)`, `shelf:evals/triggering (2)`,
`shelf:evals/verification-root-cause (4)`, and `shelf:tests/ non-hooks suites (48 files,
7 dirs)` under the fork-frozen block. Counts are a snapshot and drift by design.

**Cards deferred; promote via `_index` status.**

## See

- Source: `tests/`, `evals/`, `.github/workflows/ci.yml:29-35`
