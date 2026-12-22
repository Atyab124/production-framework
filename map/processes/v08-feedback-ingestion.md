---
type: process
cluster: C12
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [a session's observed friction or save; EXTERNAL - the user-level feedback skill]
produces: [doc:docs/FEEDBACK.md, and by its mtime - hook:stop window reset, hook:session-start U-04 warning, skill:configure-project-gates re-run]
---

# v08 — Feedback ingestion

A session's friction lands in one file, and that file's modification time is what three
other movements actually read.

## Input → Movement → Output

**Input:** an observation from a live session — a gate that fired wrongly, a harness failure,
a mechanism that paid for itself. **Movement:** something appends an entry to
`docs/FEEDBACK.md`; the append advances the file's mtime. **Output:** the entry itself, plus
three mtime-keyed consequences — the escalation window resets, the next SessionStart warns
that gates are stale, and `configure-project-gates` becomes due.

## Why this shape

**The mtime is the mechanism.** No consumer parses FEEDBACK's content; all three compare its
timestamp against a stored one. That is why the escalation gate resets on *any* write
(`hooks/stop:114-116`) — it asks for an entry, not a good entry — and why the file can be
2472 lines of prose with no schema and still drive three automated behaviours.

The consequence is a collision worth knowing before editing anything here: the path is
load-bearing, the format is not. A later stage can replace this hand-authored log with a
script-regenerated index **at the same path**, and every mtime-watcher keeps working
(collision C-13).

## The half this repo does not own

**Feedback authoring has no owning file inside the subject tree.** The `feedback` skill is
user-level, at `C:\Users\atyab\.claude\skills\feedback\SKILL.md`, outside this repo entirely.
This card documents the **sink and its consumers**; the author is external and unversioned
with the framework. That is the slice-0 Q-8 disposition, recorded rather than resolved — the
verb is honestly a half-verb until an in-repo authoring skill lands.

## Steps

1. A session observes friction or a save. The trigger is a human or agent decision; there is
   no hook that initiates this.
2. The external `feedback` skill (path above) drafts the entry. Nothing in this repo
   constrains its shape.
3. The entry is appended to `docs/FEEDBACK.md`. The file is priority-ordered by section, and
   its own conventions live at `docs/FEEDBACK.md:15-21` ("How to use this file") and
   `:494` ("How to extend this file"). That line number moved by one while this card was
   being written — the file is appended to concurrently, so its citations drift fastest in
   the map.
4. **Consumer 1 — the escalation window.** `hooks/stop` reads the mtime (`hooks/stop:93`,
   `:97-98`); a newer mtime than the stored window key resets denies, bypasses and the
   escalated flag (`:114-116`). See [v06](v06-stop-digest-escalation.md).
5. **Consumer 2 — the freshness warning.** `hooks/session-start` warns when
   `.framework-state/active-gates.yaml` is older than FEEDBACK (`hooks/session-start:45-48`).
   See [v01](v01-bootstrap-injection.md).
6. **Consumer 3 — the re-run trigger.** `configure-project-gates` fires when the
   `## Active Gates` `last_configured:` stamp is older than FEEDBACK's mtime
   (`skills/configure-project-gates/SKILL.md:25`). See [v09](v09-gate-reconfiguration.md).

## If you change this

- **Hits:** any write to `docs/FEEDBACK.md` — including a whitespace fix — resets the
  escalation window at `hooks/stop:114-116` and makes the gate re-run due at
  `skills/configure-project-gates/SKILL.md:25`. Moving or renaming the file breaks all three
  consumers silently, since each degrades to "no file, no warning".
- **Does not hit:** **`docs/PROJECT-PLAN.md` and its incident table.** That is the obvious
  wrong next noun — a FEEDBACK entry is framework design input, an incident row is project
  history, and the only structural check that enforces one looks exclusively at PROJECT-PLAN
  (`scripts/structural-check.sh:36`, Rule 43). Writing feedback never satisfies it. Nor does
  this hit `.framework-state/active-gates.yaml` directly: FEEDBACK makes a re-run *due*;
  [v09](v09-gate-reconfiguration.md) is what performs it.

## Surfaces

| Surface | Role |
|---|---|
| **External** user-level `feedback` skill | the author — outside this repo |
| Humans and agents | append entries; read top-to-bottom when working on the plugin |
| `hooks/stop` | mtime resets the escalation window |
| `hooks/session-start` | mtime drives the U-04 staleness warning |
| `skills/configure-project-gates` | mtime is one of four re-run triggers |

## See

- Objects: [feedback-flywheel (C12)](../objects/feedback-flywheel/CONTEXT.md) ·
  [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md)
- Source: `docs/FEEDBACK.md` (sink); consumers `hooks/stop`, `hooks/session-start`,
  `skills/configure-project-gates/SKILL.md`
