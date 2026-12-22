---
type: process
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [state:active-gates.yaml, state:session.json, state:active-agents.jsonl, the tool call payload]
produces: [permissionDecision allow or deny, state:decision-log.jsonl, state:bypass-log.jsonl, state:warn-counts.json, state:active-agents.jsonl]
---

# v03 — Gate enforcement (PreToolUse)

The only movement in the repo that can stop a tool call before it runs.

## Input → Movement → Output

**Input:** every `Edit`, `Write`, `Bash`, `Skill`, `Agent`, `Task`, `Read` and `mcp__*` call,
plus the activation set on disk. **Movement:** `hooks/pre-tool-use` walks a fixed order —
kill switch, session-wide bypass, parse, sub-agent scope, universal floor, configurable
gates, tier gate — and returns on the first branch that denies. **Output:** one
`permissionDecision` of `allow` or `deny`, and an append to the decision or bypass log.

## Why this shape

**Skills persuade and the catalog describes; this is the layer with teeth.** A gate exists
only because this file prints `permissionDecision: deny` (`hooks/pre-tool-use:241`) and
Claude Code honours it. Everything else is documentation of what it does.

Order *is* the contract. The kill switch runs before anything can deny (`:504-507`), so a
broken gate is always escapable; session-wide bypass demands a reason or it denies itself
(`:524-526`), so the escape hatch cannot be used silently. The bypass grammar is three-tier
by design (`:19-22`) and every use is logged (`:32`, `:240`) — that log is the input to
[v06](v06-stop-digest-escalation.md), which is what stops bypassing from being free.

## Steps

1. Wired at `hooks/hooks.json:27-37`; matcher `Edit|Write|Bash|Skill|Agent|Task|Read|mcp__.*`
   (`:29`) — a tool outside that set never reaches this file.
2. Load paths: `active-gates.yaml` (`hooks/pre-tool-use:34`), `warn-counts.json` (`:35`),
   kill switch (`:36`), `bypass-log.jsonl` (`:32`).
3. Kill switch `.framework-state/PF_GATES_DISABLED` short-circuits, logging every invocation
   (`:504-507`).
4. `PF_BYPASS_ALL=1` without `PF_BYPASS_REASON` is itself denied (`:524-526`); with one, it
   logs and allows (`:528`).
5. On an `Agent`/`Task` dispatch: record `scope_write` / `scope_read` to
   `.framework-state/active-agents.jsonl` (`:453-458`), then check the new dispatch's
   `scope_read` against in-flight `scope_write` (`:375-435`, deny at `:435`).
6. Universal floor by tool — `Read` heavy-read counter (`:575`, deny `:590`); `Bash`
   destructive-ops (`:614-618`) and dep-add (`:621-625`); `Edit`/`Write` write-scope via
   `hooks/v2-6-helpers.sh:88` (deny `:149`), `no-pii-in-logs` (`:691-694`),
   `data-loss-disclosure` (`:705-708`).
7. Configurable gates, applied only if listed in the yaml — `worktree-preflight` (`:312-334`),
   `builder-execute-verb-scope` (`:343-348`), `find-similar-implementations` (`:487`). Warn
   tier escalates to block past `max_per_session` (`:270-292`).
8. Tier gate last: inline `PF_BYPASS=tier-selection` inside the command string is honoured
   (`:735`), env bypass at `:754`, otherwise a question-shaped deny (`:781`).
9. Default `allow` (`:232`, reached at `:785`).

## If you change this

- **Hits:** any edit here hits CI immediately — `bash -n` plus four regression suites
  (`.github/workflows/ci.yml:22-35`). Changing the matcher at `hooks/hooks.json:29` changes
  which tool calls reach the enforcer at all. Changing a `deny()` message hits every agent
  that reads the denial text to decide what to do next, and hits
  [v06](v06-stop-digest-escalation.md)'s digest, which counts by gate id.
- **Does not hit:** **`docs/catalog/hard-gates.md` and `.framework-state/active-gates.yaml`.**
  That is the obvious wrong next noun — the catalog *describes* 47 gates and the yaml
  *selects* them, but a gate with no branch in this file does not fire however it is
  catalogued or configured, and nothing checks that the three agree beyond a count lint at
  `scripts/structural-check.sh:98`.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | supplies the payload, honours the decision |
| Sub-agents | receive denials as tool errors, mid-task |
| `.framework-state/` (C8) | activation read; four logs written |
| `hooks/v2-6-helpers.sh` | write-scope and migration-precondition branches |
| `.github/workflows/ci.yml` | syntax + four regression suites |

## See

- Objects: [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md) ·
  [agents (C5)](../objects/agents/CONTEXT.md)
- Source: `hooks/pre-tool-use` (787 lines), `hooks/v2-6-helpers.sh`, `hooks/hooks.json:27-37`
