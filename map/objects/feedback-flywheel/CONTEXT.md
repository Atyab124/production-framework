---
type: object
cluster: C12
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: docs/FEEDBACK.md
---

# Feedback flywheel

`FEEDBACK.md`, `PROJECT-PLAN.md`, `cycle-state.md` and the two runtime logs that feed them
— the loop by which the framework's own friction becomes its next version.

## Why this shape

**A file's modification time is load-bearing here, not just its contents.** `hooks/stop`
counts denies and bypasses since `docs/FEEDBACK.md` was last modified
(`hooks/stop:93`, `:97-98`) and keeps that window in `feedback-pressure.json`
(`hooks/stop:94`). Past threshold — 3 bypasses or 10 denies with zero new entries — the
Stop is blocked once with a triage instruction; writing *anything* to `FEEDBACK.md`
advances the mtime and resets the window (`hooks/stop:12-19`). The same mtime is one of the
gate re-run triggers (`CLAUDE.md:237`). Two independent mechanisms key on one timestamp.

That is what makes this a flywheel rather than a log: telemetry accumulates in
`decision-log.jsonl`, `hooks/stop` turns it into a per-turn digest (`hooks/stop:82`), and
the escalation gate refuses to let the session end quietly when the digest has been ignored
too long. Before v2.8.0 the digest was a nudge with nothing under it.

**`FEEDBACK.md` will change kind without changing path (C-13).** Today it is a
hand-authored 2470-line pattern-organized design input, explicitly *not* an incident log —
that lives in a separate archive (`docs/FEEDBACK.md:5`). A later stage makes it a
script-regenerated index at the same path, precisely so the mtime-watchers keep working.

## Shape

- `docs/FEEDBACK.md` — 2472 lines. Framing at `:3`; archive pointer at `:5`; last reshape
  note at `:11`; sections `§1`–`§21` plus later appended cycle retrospectives; extension
  protocol at `:494`.
- `docs/PROJECT-PLAN.md` — 502 lines, this repo's own instance (C-11). Phase status (`:11`),
  Open Findings (`:83`), Incident Table (`:460`), Regression Scope Catalog (`:476`),
  Maintenance protocol (`:491`).
- `docs/cycle-state.md` — 22 lines; the *current* cycle's dispatch order (`:7`), sequencing
  notes (`:13`), Open Handover (`:20`). Rewritten per cycle, not appended.
- `.framework-state/decision-log.jsonl` — the deny/warn/bypass source (`hooks/stop:48`).
- `.framework-state/bypass-log.jsonl` — the bypass record (`hooks/pre-tool-use:32`).
- `.framework-state/feedback-pressure.json` — 72 B; the window state.
- `gate:feedback-loop-escalation` — universal floor, added v2.8.0.

## Connected to

- **owns:** `doc:docs/FEEDBACK.md` · `doc:docs/PROJECT-PLAN.md` · `doc:docs/cycle-state.md`
- **owned-by:** `hooks/stop` — it is the only automated reader, and the only thing that
  turns these documents into an obligation.
- **joins:** `framework-state` (C8) supplies both logs and the pressure file ·
  `gates` (C7) — `feedback-loop-escalation` is a gate, and FEEDBACK's mtime re-triggers
  `configure-project-gates` · `hooks-runtime` (C6) writes every input ·
  `templates-and-onboarding` (C9) holds the PROJECT-PLAN *stamp*
- **looks-like-but-is-not:** `templates/PROJECT-PLAN.template.md` (C9) — the blank, not
  this instance (C-11). And `docs/handovers/` + `docs/reconciliation/` (C15) are cycle
  *outputs*, not the flywheel state: `cycle-state.md` points forward, those record backward.

## If you change this

- **Hits:** writing to `docs/FEEDBACK.md` hits `hooks/stop` on the next turn — it resets
  the escalation window immediately, whatever you wrote. It also hits
  `configure-project-gates`, which treats "FEEDBACK.md modified after `last_configured`"
  as a re-run trigger (`CLAUDE.md:237`). Moving the file breaks both: the watchers key on
  the literal path `docs/FEEDBACK.md` (`hooks/stop:93`).
- **Does not hit:** **the gate set, directly.** The obvious wrong next noun is
  `.framework-state/active-gates.yaml` — logging friction does not deactivate the gate that
  caused it; it only re-arms the skill that *proposes* changes, and that still needs a human
  ratification. Editing `docs/cycle-state.md` hits no hook at all — no code reads it.

## Surfaces

| Surface | Role |
|---|---|
| `hooks/stop` | reads FEEDBACK mtime + decision-log; may block once |
| `skill:configure-project-gates` | re-triggered by FEEDBACK mtime |
| Dispatched agents | read `docs/cycle-state.md` for open handovers |
| Humans | author all three docs; ratify gate changes |
| `scripts/structural-check.sh` | requires an incident row in PROJECT-PLAN (`:92`) |

## See

- Source: `docs/FEEDBACK.md`, `docs/PROJECT-PLAN.md`, `docs/cycle-state.md`
