---
type: process
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [template:STACK-PATTERNS.template.md, the completed Write or Edit payload]
produces: [state:mig-dry-apply-pending.jsonl - no census line; see note]
---

# v05 — Migration dry-apply

After a migration file is written, apply it somewhere disposable and catch the SQL errors a
pre-dispatch grep cannot see.

## Input → Movement → Output

**Input:** a completed `Write` or `Edit` whose path looks like a migration, plus the
project's declared stack contract. **Movement:** `hooks/post-tool-use` sources the helper and
calls `run_mig_dry_apply`, which checks the path shape, then checks that the project declared
`supabase_branching: true`, and stops there if it did not. **Output:** on a qualifying
project, a pending row at `.framework-state/mig-dry-apply-pending.jsonl`; on every other
project, nothing.

## Why this shape

**This is the only hook that runs after the damage is already written, and it is honest
about it:** "it does NOT block the tool call that already completed"
(`hooks/post-tool-use:15-16`). PostToolUse cannot deny, so Gate B is a *predicate* — it
records a pending apply, and the actual block-the-next-dispatch wiring was deferred to
pre-tool-use (`:16-17`).

The conservative default is the load-bearing choice: with no `supabase_branching: true`
declaration anywhere, the helper returns silently (`hooks/v2-6-helpers.sh:438-443`). A
migration gate that fired on every project with a `migrations/` folder would be noise on
every project that does not have a disposable branch DB to apply against.

**Universe note.** The hook is wired and runs on every `Edit|Write`, so the movement is
`live`. Its gate `mig-dry-apply` is stack-conditional S-10 and **dormant for this repo** —
the framework ships no Postgres and no migrations. Per the standing slice-0 call, dormancy
is a config value, not deadness.

**Census note.** `state:mig-dry-apply-pending.jsonl` has **no line in**
[../objects/_index.md](../objects/_index.md). That is correct, not a gap: the census enumerates
state files present on disk, and because this gate is dormant here the file has never been
written. It becomes a durable noun only in a project that declares `supabase_branching: true`.

## Steps

1. Wired at `hooks/hooks.json:51-61`, matcher `Edit|Write` (`:53`) — fires after the tool
   call succeeded.
2. Per-project kill switch: `.framework-state/v2-6-disabled` short-circuits the whole hook
   (`hooks/post-tool-use:34`).
3. Parse `tool_name`, `file_path`, `command` out of the payload with grep + sed, no `jq`
   (`hooks/post-tool-use:40-42`), and normalise Windows separators (`:44`).
4. Source `hooks/v2-6-helpers.sh` if present and call `run_mig_dry_apply`, failures swallowed
   (`:50-55`); the hook exits 0 unconditionally (`:58`).
5. Inside the helper: honour `PF_BYPASS=mig-dry-apply` (`hooks/v2-6-helpers.sh:423-424`).
6. Path predicate — `*/supabase/migrations/*.sql`, `*/migrations/*.sql`,
   `*/db/migrations/*.sql` (`:430`).
7. Stack predicate — require `supabase_branching: true` in STACK-PATTERNS, falling back to
   `templates/STACK-PATTERNS.template.md`; absent, return silently (`:438-443`).
8. Record the pending apply to `.framework-state/mig-dry-apply-pending.jsonl` (`:458`); a
   bash hook cannot invoke the Supabase MCP tool end-to-end (`:451`).

## If you change this

- **Hits:** widening the path predicate at `:430` changes which files are treated as
  migrations by this movement. Removing the stack predicate at `:438-443` would activate the
  gate on every project with a `migrations/` folder. Changing the matcher at
  `hooks/hooks.json:53` changes which completed tool calls reach the hook at all.
- **Does not hit:** **Gate A, `mig-precondition-disclosure`.** That is the obvious wrong next
  noun — it lives in the same helper file (`hooks/v2-6-helpers.sh:168`) and covers the same
  migration files, but it runs at PreToolUse inside
  [v03](v03-gate-enforcement-pretool.md) and can actually deny. Editing Gate B leaves Gate A
  untouched. Nor does this hit `.framework-state/active-gates.yaml`: the yaml never
  enumerates the dormant stack set (collision C-2) — read `docs/catalog/hard-gates.md` for it.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | fires PostToolUse; cannot be blocked by it |
| `hooks/v2-6-helpers.sh` | owns the predicate body |
| STACK-PATTERNS (C9) | the declaration that activates the gate; ghost instance here |
| `.framework-state/` (C8) | pending ledger; `v2-6-disabled` kill switch |
| Consumer projects | the only place this gate is non-dormant |

## See

- Objects: [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md) ·
  [templates-and-onboarding (C9)](../objects/templates-and-onboarding/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md)
- Source: `hooks/post-tool-use` (58 lines), `hooks/v2-6-helpers.sh:402-459`
