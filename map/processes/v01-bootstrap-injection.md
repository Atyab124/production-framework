---
type: process
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [skill:using-production-framework, file:CLAUDE.md, state:active-gates.yaml, doc:docs/FEEDBACK.md, script:framework-state-init.sh]
produces: [session context (CTO identity + skill body), state:session-start.json]
---

# v01 — Bootstrap injection

Every new, cleared or compacted session is handed a CTO identity and one skill body before
the user's first word is read.

## Input → Movement → Output

**Input:** a SessionStart event with matcher `startup|clear|compact`, plus whatever is on
disk at `.framework-state/` and the project's `CLAUDE.md`. **Movement:** `hooks/session-start`
runs four freshness checks, reads one skill file off disk, escapes it without `jq`, and wraps
it in an identity block. **Output:** a single `additionalContext` string injected into the
session's opening context, and one line of state at `.framework-state/session-start.json`.

## Why this shape

**The framework has exactly one moment where it can speak before the model decides
anything, and it spends all of it on one file.** Nothing here enumerates gates, cycles or
agents — it injects `using-production-framework` whole and lets that route
(`hooks/session-start:87`). The alternative, a summary written into the hook, would be a
second spec that drifts from the skill.

The freshness check is a *warning*, not a deny, and it is prepended to the same string
(`hooks/session-start:91`) rather than emitted separately: a SessionStart hook has one
output channel, so a second concern has to ride the first or be silent.

## Steps

1. Claude Code fires SessionStart; `hooks/hooks.json:3-13` dispatches through the polyglot
   wrapper (`:9`), matcher `startup|clear|compact` at `hooks/hooks.json:5`.
2. Resolve `PLUGIN_ROOT` from the script's own location (`hooks/session-start:12`) and seed
   `.framework-state/` by running `scripts/framework-state-init.sh` (`:18-19`).
3. U-04 `active-gates-fresh`, four checks in order — no `## Active Gates` section in the
   project `CLAUDE.md` (`:36`); no `active-gates.yaml` (`:40-42`); the yaml older than
   `docs/FEEDBACK.md` (`:45-48`); the yaml older than 14 days (`:52-60`). Each sets one
   warning string; none blocks.
4. Record the run to `.framework-state/session-start.json` (`:74`).
5. Read the bootstrap body — `skills/using-production-framework/SKILL.md` (`:87`). A read
   failure degrades to an error string, not an exit.
6. Prepend the U-04 warning if one was set (`:91`).
7. Escape for JSON with bash parameter substitution, no `jq` (`:103`, applied at `:113`).
8. Wrap in the `<EXTREMELY_IMPORTANT>` CTO identity block — "You delegate; you do not
   implement" (`:114`).
9. Emit per host: Cursor (`:117`), Claude Code `hookSpecificOutput.additionalContext`
   (`:119-120`), bare `additionalContext` fallback (`:122`).

## If you change this

- **Hits:** editing `skills/using-production-framework/SKILL.md` changes every session's
  opening context with no other edit — it is injected whole. Renaming or moving that folder
  breaks `:87` silently (the read failure degrades to an error string in context). Changing
  the identity block at `:114` changes the role the session adopts. Adding a fifth U-04
  check hits the same single output string.
- **Does not hit:** **`GEMINI.md` and `skill:using-superpowers`.** That is the obvious wrong
  next noun — `GEMINI.md` loads `skills/using-superpowers/` directly and never reaches this
  hook, so Gemini and Claude Code bootstrap into different identities from one repo
  (collision C-5). Nor does this hit gate *enforcement*: the U-04 output is warning text,
  and the activation set is read fresh by [v03](v03-gate-enforcement-pretool.md) on every
  PreToolUse regardless of what this hook said.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | fires the event, consumes `additionalContext` |
| `hooks/run-hook.cmd` | invokes the script on Windows |
| `.framework-state/` (C8) | seeded here; `session-start.json` written here |
| The CTO session | the sole reader of the injected string |
| Humans | edit the injected skill, not the hook |

## See

- Objects: [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [entry-and-routing (C1)](../objects/entry-and-routing/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md)
- Source: `hooks/session-start`, `hooks/hooks.json:3-13`
