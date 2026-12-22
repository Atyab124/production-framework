---
type: process
cluster: C3
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [skill:using-production-framework, skill:cto-mode, skill:cycle-selection, skill:tier-selection, agent (all 12), doc:docs/cycle-state.md]
produces: [sub-agent dispatches with output_files and scope_write, doc:docs/cycle-state.md, the cycle's named artifact files]
---

# v07 — Sub-agent dispatch

The entry session classifies a task into one of eight cycles and three tiers, then hands
bounded work to named specialists instead of doing it.

## Input → Movement → Output

**Input:** a task-shaped prompt and the routing table the bootstrap injected. **Movement:**
the session invokes `cto-mode`, which invokes `cycle-selection` for the playbook and
`tier-selection` for the rigor, runs three cheap pre-wave checks, then dispatches the cycle's
agent graph — parallel where write-scopes are disjoint, sequential where they are not.
**Output:** one dispatch per role, each carrying `output_files:` and `scope_write:`, plus the
handover state in `docs/cycle-state.md`.

## Why this shape

**This is the v1-to-v2 fork rationale made executable: the CTO delegates and does not
implement** (`skills/cto-mode/SKILL.md:25`). v1's single session did everything in one
context and skills silently stopped firing; the fix was to make the orchestrator's only
outputs be classifications, dispatches and a synthesis.

Two decisions are load-bearing. **Cycle before tier**, always — the cycle picks the agent
graph and the tier scales it (`skills/tier-selection/SKILL.md:3`), so choosing rigor first
would scale a graph nobody had chosen. And **tier follows the root cause, not the symptom**
(`tier-selection:35`): a one-line visible bug whose cause touches schema or state
reconciliation is Tier 3.

This is the one verb whose enforcement is entirely external. Nothing in these skill bodies
can stop a session that ignores them — the teeth are four gates inside
[v03](v03-gate-enforcement-pretool.md).

## Steps

1. Routing: any task that builds, fixes, refactors, audits, optimizes or migrates goes to
   `cto-mode`; so does any decision or design request without code
   (`skills/using-production-framework/SKILL.md:19-28`).
2. Answer the CTO question card before acting — including "does what you're about to build
   ALREADY exist?" and the boundary-crossing question (`skills/cto-mode/SKILL.md:11-16`).
3. Classify the cycle — 1 of 8 (`skills/cycle-selection/SKILL.md:61`), question card at
   `:8-12`, and write the dispatch order to `docs/cycle-state.md` (`:43`).
4. Classify the tier — question card at `skills/tier-selection/SKILL.md:8-14`; the three
   tiers at `:49-53`; in doubt, step up (`:14`).
5. If the next step needs more than three files of source reading, dispatch a researcher
   first — the main session never burns context on background reads
   (`skills/cto-mode/SKILL.md:44`).
6. Pre-wave checks: boundary-coverage — confirm the union of Builder `scope_write` paths
   covers every crossing on the critical path (`:77`) — and the batch manifest passed down to
   every parallel executor (`:79`).
7. Dispatch the cycle's agent graph, parallel where independent (`:46`, two Builders at
   `:71`); each dispatch names the file its successor reads. The 12 roles are listed at
   `skills/using-production-framework/SKILL.md:64`; their prompts live in `agents/`.
8. Mediate handovers — the CTO reads both files and confirms fit before dispatching the
   consumer (`skills/cto-mode/SKILL.md:47`).
9. Close with `gate-3-production-check` (`:48`), then synthesize at most 30 lines for the
   user (`:50`).

## If you change this

- **Hits:** editing `agents/<role>.md` changes what that specialist does on every future
  dispatch and nothing else. Editing the cycle trigger list at
  `skills/cycle-selection/SKILL.md:45` changes which playbook a task lands in. Adding a Tier 3
  trigger at `skills/tier-selection/SKILL.md:11` widens the full agent graph. Every dispatch
  is also shaped by [v03](v03-gate-enforcement-pretool.md)'s `cycle-selection-before-dispatch`,
  `tier-selection-on-task-shape`, `builder-execute-verb-scope` and `worktree-preflight`, and
  its `output_files:` is recorded for [v04](v04-output-verification-subagentstop.md).
- **Does not hit:** **`agents/cto.md`.** That is the obvious wrong next noun and it does not
  exist — the CTO is the entry session's role, installed by
  [v01](v01-bootstrap-injection.md), not a sub-agent (collision C-3). Finding nothing is
  correct; do not create it. Editing these skills also does not hit the gate ids that share
  their names (collision C-9): changing `skills/tier-selection/` does not change the
  `tier-selection-on-task-shape` gate.

## Surfaces

| Surface | Role |
|---|---|
| The CTO session | the only executor of this movement |
| `agents/` (C5) | 12 system prompts, one per dispatched role |
| `hooks/pre-tool-use` | four gates enforce what the skills only prescribe |
| `docs/cycle-state.md` (C12) | dispatch order and open handovers |
| `.framework-state/active-agents.jsonl` (C8) | in-flight scope ledger |

## See

- Objects: [skills-pf-core (C3)](../objects/skills-pf-core/CONTEXT.md) ·
  [agents (C5)](../objects/agents/CONTEXT.md) ·
  [entry-and-routing (C1)](../objects/entry-and-routing/CONTEXT.md) ·
  [gates (C7)](../objects/gates/CONTEXT.md) ·
  [feedback-flywheel (C12)](../objects/feedback-flywheel/CONTEXT.md)
- Source: `skills/cto-mode/SKILL.md`, `skills/cycle-selection/SKILL.md`,
  `skills/tier-selection/SKILL.md`, `agents/`
