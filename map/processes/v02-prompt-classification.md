---
type: process
cluster: C6
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [state:session.json, the raw user prompt]
produces: [state:session.json, state:trigger-audit.jsonl, question card as additionalContext]
---

# v02 — Prompt classification

Every prompt is sorted into task-shaped or not, which decides both whether the tier gate
arms and whether a question card is injected.

## Input → Movement → Output

**Input:** the UserPromptSubmit payload for every prompt, matcher `*`. **Movement:**
`hooks/user-prompt-submit` drops two classes of non-prompt, regex-matches the body against
three ordered work-verb families, and writes the verdict to session state. **Output:**
`last_prompt_task_shape` in `.framework-state/session.json`, one audit line, and — only on a
task-shaped prompt — a question card of at most ten lines as `additionalContext`.

## Why this shape

**The tier gate used to fire on continuation prompts, so the fix had to live earlier than
the gate.** Classification happens once, at the prompt boundary, and the enforcer downstream
reads a boolean instead of re-deriving intent from a tool call
(`hooks/user-prompt-submit:6-8`). Two filters run *before* classification because a
`<system-reminder>` payload (`:60`) and a bare "continue" (`:69`) are the two ways a
non-prompt used to re-arm the gate.

The card asks and never blocks (`:139`). That is the v2.7.0 thesis: "question-injection at
decision points, not gate-multiplication" (`:14`). Deny-tier enforcement stays in
[v03](v03-gate-enforcement-pretool.md); this hook always exits 0 (`:30`).

## Steps

1. Wired at `hooks/hooks.json:15-25`, matcher `*` (`:17`).
2. Filter 1 — drop `<system-reminder>` and `<task-notification>` payloads; they are never
   user prompts (`hooks/user-prompt-submit:60`).
3. Filter 2 — drop continuation directives ("yes", "continue", "proceed", "lgtm" and ~20
   more); they must not re-arm gates (`:69`).
4. Extract the prompt body from the JSON with grep + sed, no `jq` (`:81`).
5. Classify, most specific shape first: migration verbs (`:87`), then debug verbs (`:89`),
   then build verbs (`:91`). No match leaves `TASK_SHAPE="false"` (`:83`) — pure questions
   get no ceremony.
6. Write session state — `last_user_prompt_at` (`:113`), `last_prompt_task_shape` (`:114`) —
   and reset the per-deliverable heavy-read counter (`:115-116`).
7. Append one line to `.framework-state/trigger-audit.jsonl` with shape, card kind and a
   prompt prefix (`:134-135`).
8. Emit the matching card — migration (`:145`), debug (`:154`), or generic build (`:163`) —
   escaped and wrapped as `additionalContext` (`:184`, non-Claude fallback `:186`).

## If you change this

- **Hits:** the three regexes at `:87`, `:89`, `:91` are the arming predicate for the whole
  `tier-selection` gate — a verb added here makes the gate fire on a new class of prompt at
  `hooks/pre-tool-use:780-781`. Editing a card body changes what the CTO is asked before it
  acts. Adding a filter at `:60`/`:69` disarms the gate for that prompt class.
- **Does not hit:** **`.framework-state/active-gates.yaml`.** That is the obvious wrong next
  noun — classification arms *one already-active* gate; it cannot activate or deactivate any
  gate, which is [v09](v09-gate-reconfiguration.md)'s job alone. It also does not hit
  `docs/cycle-state.md`: the card asks "cycle + tier?" but nothing here writes the answer.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code runtime | fires the event, consumes `additionalContext` |
| `hooks/pre-tool-use` | reads `last_prompt_task_shape` to decide whether to arm |
| `.framework-state/session.json` (C8) | the durable verdict |
| `.framework-state/trigger-audit.jsonl` (C8) | append-only classification record |
| Humans | tune the verb regexes; no generated files |

## See

- Objects: [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md) ·
  [skills-pf-core (C3)](../objects/skills-pf-core/CONTEXT.md)
- Source: `hooks/user-prompt-submit`, `hooks/hooks.json:15-25`
