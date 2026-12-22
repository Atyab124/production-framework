---
type: object
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: hooks/hooks.json
---

# Hooks runtime

Six executable hooks, one shared helper library, the Windows wrapper and two wiring
manifests — the only place in the repo where a rule can actually stop a tool call.

## Why this shape

**Everything else in this repo is prose an agent may ignore; this is the layer with
teeth.** Skills persuade, the catalog describes, the yaml configures — but a gate only
exists because `hooks/pre-tool-use` prints `permissionDecision: deny`
(`hooks/pre-tool-use:241`) and Claude Code honours it. That is why C6 is the load-bearing
cluster and why its 787-line enforcer is the largest single artifact in the tree.

The shape follows the hook event contract, not the gate taxonomy: one file per Claude Code
event, each doing whatever gating that event can reach. Enforcement therefore splits by
*when it can fire*, not by what it protects — the same gate family appears at PreToolUse
(pre-emptive deny) and at SubagentStop (post-hoc `decision: block`). `post-tool-use` fires
after the tool already ran, so it is explicitly advisory: "it does NOT block the tool call
that already completed" (`hooks/post-tool-use:15-16`).

Ordering inside `pre-tool-use` is itself the contract: kill switch first
(`hooks/pre-tool-use:504`), session-wide bypass (`:522`), then parse
(`:533`), then the checks. Sub-agent scope checks run *before* the universal floor and the
docs auto-allow, deliberately (`hooks/pre-tool-use:654`).

## Shape

- `hooks/hooks.json` — 76 lines, the canonical wiring. Six events, each dispatched through
  the wrapper: SessionStart (matcher `startup|clear|compact`, `:5`), UserPromptSubmit
  (`:15-17`), PreToolUse (matcher `Edit|Write|Bash|Skill|Agent|Task|Read|mcp__.*`, `:29`),
  SubagentStop (`:39-41`), PostToolUse (matcher `Edit|Write`, `:53`), Stop (`:63-65`).
- `hooks/pre-tool-use` — 787 lines. Reads `.framework-state/active-gates.yaml` (`:34`),
  kill switch (`:36`), three-tier bypass grammar (`:19-22`), `allow()`/`deny()` emitters
  (`:232`, `:241`). Check order: heavy-read floor on Read (`:575`, deny at `:590`),
  destructive-ops + dep-add on Bash (`:610`), sub-agent tier inheritance (`:630`), MCP
  (`:640`), universal floor on Edit/Write (`:673`), tier-selection (`:717`, deny at `:781`),
  default allow (`:785`).
- `hooks/session-start` — 125 lines. Injects the CTO identity block (`:114`) around the
  bootstrap skill body it reads at `:87`.
- `hooks/user-prompt-submit` — 190 lines. Task-shape classification (`:75`) sets
  `last_prompt_task_shape` (`:114`) so the tier gate arms only on task-shaped human
  prompts; injects a <=10-line question card as `additionalContext` (`:138`).
- `hooks/subagent-stop` — 174 lines. Emits `decision: block` on missing declared outputs
  (`:59-61`); counts parallel returns in a window (`:91`), flags a wave (`:123`), and
  clears when a matching `docs/reconciliation/<wave-id>*.md` exists (`:138`).
- `hooks/stop` — 170 lines. Delta digest keyed on `stop-digest-cursor` (`:49`), counting
  deny/warn/bypass (`:69-71`); feedback-pressure window keyed to `docs/FEEDBACK.md` mtime
  (`:86-93`).
- `hooks/post-tool-use` — 58 lines. Gate B `mig-dry-apply` predicate; stack-conditional
  (`:9`), advisory-only (`:11`).
- `hooks/v2-6-helpers.sh` — 459 lines, 5 functions: `record_expected_outputs` (`:44`),
  `check_write_scope` (`:88`), `check_mig_precondition_disclosure` (`:168`),
  `verify_expected_outputs_at_stop` (`:292`), `run_mig_dry_apply` (`:422`).
- `hooks/run-hook.cmd` — 54 lines, cmd/bash polyglot; probes three bash locations
  (`:29`, `:33`, `:39`) and exits silently if none is found (`:45`).
- `hooks/hooks-cursor.json` — 10 lines. Wires **one** event, `sessionStart` (`:4-7`).
  That is 1 of the 6 that `hooks.json` wires — the C-8 asymmetry, now measured.

## Connected to

- **owns:** `hook:session-start` · `hook:user-prompt-submit` · `hook:pre-tool-use` ·
  `hook:post-tool-use` · `hook:subagent-stop` · `hook:stop` · `helper:v2-6-helpers.sh` ·
  `helper:run-hook.cmd` · `manifest:hooks/hooks.json` · `manifest:hooks/hooks-cursor.json`
- **owned-by:** the Claude Code hook event contract (external).
- **joins:** `state:active-gates.yaml` (C8) is read on every PreToolUse ·
  every `state:*.jsonl` (C8) is written here · `shelf:tests/hooks` (C11) is the only
  CI-wired test dir · `.github/workflows/ci.yml` syntax-checks all 7 shell files
  (`:22-27`) · `skill:using-production-framework` (C1) is the body `session-start` injects
- **looks-like-but-is-not:** the **gate catalog** (C7). `docs/catalog/hard-gates.json`
  describes 47 gates; the hooks implement a subset. A gate in the catalog with no hook
  branch does not fire. Also not `templates/` (C9) — those ship out, hooks stay here.

## If you change this

- **Hits:** any edit to a hook hits CI immediately — `bash -n` on all seven files plus four
  regression suites (`.github/workflows/ci.yml:22-35`). Changing a matcher in
  `hooks/hooks.json` hits which tool calls reach the enforcer at all. Changing a `deny()`
  message hits every agent that reads the denial text to decide what to do next. Renaming
  a helper function hits `hooks/pre-tool-use` and `hooks/subagent-stop`, its two callers.
- **Does not hit:** **the gate catalog or the activation set.** The obvious wrong next noun
  is `docs/catalog/hard-gates.md` — editing a hook does not update the catalog entry, and
  nothing checks that they still agree beyond the 12-count lint in
  `scripts/structural-check.sh:125`. Nor does a hook change hit
  `hooks/hooks-cursor.json`: it wires only `sessionStart` and is not CI-referenced.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | invokes all six via `hooks/run-hook.cmd` |
| `.framework-state/` (C8) | read (`active-gates.yaml`) + written (every log) |
| `.github/workflows/ci.yml` | syntax-checks 7 files, runs 4 hook tests |
| Sub-agents | receive `deny` / `block` decisions as tool errors |
| Humans | edit; no generated hook files |

## See

- Source: `hooks/`
- As-built: `docs/windows/polyglot-hooks.md` (the wrapper)
