---
type: process
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [state:expected-outputs.jsonl, state:active-agents.jsonl, shelf:docs/reconciliation, the dispatch prompt's output_files declaration]
produces: [SubagentStop decision block, state:expected-outputs.jsonl, state:pending-reconciliation.jsonl, state:decision-log.jsonl]
---

# v04 — Output-file verification + reconciliation detection

A sub-agent that declared files must land them before it is allowed to stop, and a wave of
parallel returns must be reconciled before anything consumes it.

## Input → Movement → Output

**Input:** an `output_files:` declaration parsed at dispatch time, plus the count of
sub-agent completions inside a rolling window. **Movement:** at SubagentStop the helper
looks up the completing agent's row, tests each declared path for existence, and separately
counts how many agents returned in the last ten minutes. **Output:** either
`{"decision":"block"}` re-extending the sub-agent's operation, or a
`pending-reconciliation` marker and a one-shot reminder to the CTO.

## Why this shape

**A sub-agent that reports DONE and wrote nothing is the failure this exists to catch, and
the report is the only thing the parent sees.** Verification therefore has to run at the
stop boundary against the filesystem, not against the agent's own claim.

The retry ceiling is the interesting constraint: two blocks, then stop is accepted anyway
(`hooks/v2-6-helpers.sh:339`). An unbounded block is a hang, so the design trades a
guaranteed landing for a bounded one plus an audit line (`:341`). The reconciliation half
lives in the same hook for one reason — SubagentStop is the only event that knows a
sub-agent just returned — and counts *parallel* returns specifically (`hooks/subagent-stop:92`),
because two sequential returns are not a wave.

## Steps

1. **At dispatch** (PreToolUse, inside [v03](v03-gate-enforcement-pretool.md)):
   `record_expected_outputs` parses `output_files:` (`hooks/v2-6-helpers.sh:44`, `:52`) and
   appends a row with `retry_count: 0` (`:59-60`). A dispatch with no declaration logs a
   migration hint instead (`:69`).
2. **At stop:** `hooks/subagent-stop:64-68` sources the helper and calls
   `verify_expected_outputs_at_stop`, no-op if the helper or the v2.6 kill switch is absent
   (`:64`).
3. Find the most-recent unverified row for this `subagent_type`
   (`hooks/v2-6-helpers.sh:292`, `:300`).
4. Retry ceiling: `retry_count >= 2` accepts the stop and logs
   `expected_outputs_exhausted_retries` (`:339-342`).
5. Parse the declared paths (`:348-349`) and test each for existence (`:367`).
6. On any miss: increment the row in place with `awk` (`:370-376`), build the reason
   (`:385`), log `expected_outputs_missing_block` (`:391`), and print
   `{"decision":"block","reason":...}` (`:396`).
7. **Reconciliation half:** window is 600 seconds (`hooks/subagent-stop:32`); count
   completions and dispatches inside it (`:91-96`); derive a wave id from the window bucket
   (`:135`).
8. Append the wave to `.framework-state/pending-reconciliation.jsonl` (`:149`, `:155`), and
   clear it when any `docs/reconciliation/<wave-id>*.md` exists (`:130`, glob at `:138`).
9. Inject the one-shot reminder naming `skills/parallel-reconciliation/SKILL.md` and the
   expected doc path (`:160-161`); it fires once per wave.

## If you change this

- **Hits:** raising the ceiling at `:339` changes how many times a sub-agent is re-extended
  and how long a stuck agent hangs. Changing the window at `hooks/subagent-stop:32` changes
  both the wave id and what counts as parallel. Changing the glob at `:138` changes which
  filenames satisfy the reconciliation check — catalog gate C-04 blocks the next consuming
  dispatch on that marker.
- **Does not hit:** **`docs/handovers/` and `skill:writing-handover`.** That is the obvious
  wrong next noun — a landed `output_files` path is not a handover, and nothing in this
  movement writes or checks one. It also does not hit the *content* of the landed file: the
  test is existence only (`:367`), so an empty file satisfies it.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | fires SubagentStop, honours `decision: block` |
| Sub-agents | receive the block as an instruction to write before stopping |
| The CTO session | receives the reconciliation reminder |
| `.framework-state/` (C8) | expected-outputs ledger, pending-reconciliation, decision log |
| `docs/reconciliation/` (C15) | the artifact that clears a wave |

## See

- Objects: [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md) ·
  [agents (C5)](../objects/agents/CONTEXT.md) ·
  [working-docs (C15)](../objects/working-docs/CONTEXT.md)
- Source: `hooks/subagent-stop`, `hooks/v2-6-helpers.sh:280-400`, `hooks/hooks.json:39-49`
