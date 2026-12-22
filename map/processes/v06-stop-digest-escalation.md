---
type: process
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [state:decision-log.jsonl, state:stop-digest-cursor, doc:docs/FEEDBACK.md, state:feedback-pressure.json]
produces: [Stop additionalContext digest, Stop decision block (once per window), state:feedback-pressure.json, state:decision-log.jsonl]
---

# v06 — Stop digest + feedback-loop escalation

At the end of a turn the session is told what its gates did, and once per window it is
refused a stop until that friction is written down.

## Input → Movement → Output

**Input:** the slice of `.framework-state/decision-log.jsonl` written since the last digest,
and the mtime of `docs/FEEDBACK.md`. **Movement:** `hooks/stop` counts denies, warns and
bypasses in the delta, accumulates them into a pressure window keyed to FEEDBACK's mtime,
and compares the totals against two thresholds. **Output:** normally a one-line digest as
`additionalContext`; past threshold, a single `{"decision":"block"}` with a triage
instruction.

## Why this shape

**The digest's closing line — "Log durable friction to docs/FEEDBACK.md" — was a nudge with
no floor under it** (`hooks/stop:12-13`). v2.8.0 put a floor there: the same logs the digest
already reads become a pressure counter, and past threshold the Stop is blocked once.

Three safety properties shape the code. The window is keyed to FEEDBACK's **mtime**, so any
write at all resets it (`:114-116`) — the gate asks for an entry, not a good entry. It never
fires when `stop_hook_active` is true (`:123`, checked at `:127`), which is the documented
loop guard. And it escalates once per window (`p_escalated` at `:127`), then advances the
cursor past its own log line (`:151`) so the gate's telemetry cannot feed the next window.

## Steps

1. Wired at `hooks/hooks.json:63-73`, matcher `*` (`:65`).
2. Read the cursor `.framework-state/stop-digest-cursor` (`hooks/stop:49`) and the log's
   current length (`:54`); take only the new lines (`:65`).
3. Count `deny`, `warn` and `bypass` in the delta (`:69-71`) and rank the top gate ids
   (`:76`).
4. Build the digest string, which names `configure-project-gates` as the retune route
   (`:82`).
5. Read `docs/FEEDBACK.md`'s mtime (`:93`, `:97-98`) and the stored window at
   `.framework-state/feedback-pressure.json` (`:94`, parsed `:104-112`).
6. If FEEDBACK was written since the window opened, reset denies, bypasses and the
   escalated flag (`:114-116`); otherwise accumulate this turn's counts (`:118-119`).
7. Detect `stop_hook_active: true` in the input and suppress escalation on it (`:123`).
8. Escalate when not already escalated, not suppressed, no kill switch, and bypasses >= 3
   (`:91`) or denies >= 10 (`:92`) — condition at `:127-132`.
9. Persist the window (`:135-136`). On escalation: log the deny (`:150`), advance the cursor
   past it (`:151`), and print `{"decision":"block","reason":...}` (`:152`); non-Claude hosts
   get advisory `additionalContext` instead (`:155`).
10. Otherwise emit the digest as `hookSpecificOutput.additionalContext` (`:165`).

## If you change this

- **Hits:** the two thresholds at `:91-92` are the whole escalation predicate. Changing the
  reset key at `:114-116` changes what counts as feeding the loop. Changing the deny
  *messages* in [v03](v03-gate-enforcement-pretool.md) changes the `TOP_GATES` ranking here,
  because it groups by gate id from the same log.
- **Does not hit:** **`.framework-state/active-gates.yaml`.** That is the obvious wrong next
  noun — the digest names `configure-project-gates` as the retune route but never retunes
  anything; only [v09](v09-gate-reconfiguration.md) writes the activation set. It also does
  not hit `docs/FEEDBACK.md`: this movement reads that file's mtime and asks a human or agent
  to write it — see [v08](v08-feedback-ingestion.md) for who actually does.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | fires Stop, honours `decision: block` |
| The CTO session | reads the digest; is refused a stop on escalation |
| `.framework-state/` (C8) | decision log read; cursor + pressure file written |
| `docs/FEEDBACK.md` (C12) | mtime is the window key and the only reset |
| Non-Claude hosts | advisory only; the block schema is unverified there (`:154`) |

## See

- Objects: [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [feedback-flywheel (C12)](../objects/feedback-flywheel/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md)
- Source: `hooks/stop` (170 lines), `hooks/hooks.json:63-73`
