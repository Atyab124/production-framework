---
type: object
cluster: C8
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: .framework-state/
---

# Framework state

One committed config file and eleven gitignored runtime artifacts — the hooks' entire
memory between tool calls.

## Why this shape

**The `.gitignore` rule is the whole design in two lines.** `.gitignore:13-14` ignores
`.framework-state/*` and then negates `!active-gates.yaml`. Everything in this folder is
per-machine runtime noise *except* the gate contract, which must travel with the repo —
the comment above it says why: without the negation "every fresh clone / second machine
silently runs floor-only" (`.gitignore:10-12`). One folder, two opposite durability rules.

**Zero bytes is a valid live state.** `expected-outputs.jsonl` and
`pending-reconciliation.jsonl` are 0 B at this commit. That means no sub-agent is
mid-flight and no reconciliation is owed — it does not mean the wiring is dead. Emptiness
here is a reading, not an absence.

The append-only `.jsonl` files are the framework's only feedback substrate: `hooks/stop`
reads `decision-log.jsonl` (`hooks/stop:48`) to compute a per-turn digest, and the
escalation gate reads `feedback-pressure.json` (`hooks/stop:94`). Delete the logs and the
flywheel in C12 has nothing to turn on.

## Shape

12 files at this commit (the census names 12; slice 0 listed 9):

- `active-gates.yaml` — 7369 B, **committed**. The contract; see C7.
- `active-agents.jsonl` — dispatch/completion events; written at
  `hooks/subagent-stop:30`, read by the in-flight scope computation
  (`hooks/pre-tool-use:170`).
- `decision-log.jsonl` — every deny/warn/bypass; written `hooks/pre-tool-use:33`, read
  `hooks/stop:48`.
- `bypass-log.jsonl` — `hooks/pre-tool-use:32`; seeded by
  `scripts/framework-state-init.sh:54-56`.
- `expected-outputs.jsonl` — 0 B; the `output_files:` ledger
  (`hooks/v2-6-helpers.sh:45`, verified at `:292`).
- `pending-reconciliation.jsonl` — 0 B; wave markers (`hooks/subagent-stop:31`).
- `session.json` + `session-start.json` — per-session flags incl.
  `last_prompt_task_shape` (`hooks/user-prompt-submit:114`); seeded at
  `scripts/framework-state-init.sh:24,:31`.
- `trigger-audit.jsonl` — prompt instrumentation (`hooks/user-prompt-submit:126`).
- `warn-counts.json` — 3 B; reset to `{}` at `scripts/framework-state-init.sh:46`.
- `feedback-pressure.json` — 72 B; the escalation window (`hooks/stop:94`).
- `stop-digest-cursor` — 2 B; resynced from the decision-log line count at
  `scripts/framework-state-init.sh:50-51`.

Kill switch: `.framework-state/PF_GATES_DISABLED`, checked at `hooks/pre-tool-use:36`
and `:504`. Absent at this commit.

## Connected to

- **owns:** all 12 `state:*` census rows
- **owned-by:** `hooks-runtime` (C6) — every file here is written by a hook or by
  `framework-state-init.sh`; nothing else may write them.
- **joins:** `gates` (C7) shares `active-gates.yaml` · `feedback-flywheel` (C12) consumes
  `decision-log.jsonl` + `bypass-log.jsonl` · `scripts-and-ci` (C10) seeds the folder
- **looks-like-but-is-not:** `docs/cycle-state.md` (C12) — also "state", but hand-authored
  prose for humans and agents, never read by a hook. And `.claude/` (gitignored) is the
  user's own Claude Code state, not the framework's.

## If you change this

- **Hits:** editing `active-gates.yaml` hits `hooks/pre-tool-use` on the next tool call.
  Deleting `decision-log.jsonl` hits `hooks/stop` — the digest resyncs silently
  (`hooks/stop:59`) and the escalation window resets. Creating `PF_GATES_DISABLED` hits
  every gate at once and logs every invocation.
- **Does not hit:** **the gate catalog.** The obvious wrong next noun is
  `docs/catalog/hard-gates.json` — nothing in `.framework-state/` feeds back into the
  catalog, and clearing the logs does not un-define a gate. Deleting the runtime `.jsonl`
  files also does not hit CI: no test asserts their contents.

## Surfaces

| Surface | Role |
|---|---|
| `hooks/pre-tool-use` | reads `active-gates.yaml`, `session.json`; writes 3 logs |
| `hooks/subagent-stop` | writes `active-agents.jsonl`, `pending-reconciliation.jsonl` |
| `hooks/stop` | reads `decision-log.jsonl`; writes `feedback-pressure.json`, cursor |
| `scripts/framework-state-init.sh` | seeds session + counters on SessionStart |
| Git | tracks exactly one file here (`.gitignore:13-14`) |

## See

- Source: `.framework-state/`
