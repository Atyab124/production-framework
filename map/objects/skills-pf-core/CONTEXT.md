---
type: object
cluster: C3
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: skills/
---

# Skills — PF core

The 24 PF-original skills: the CTO's operating discipline (cycle and tier selection),
the enterprise primitives (tenancy, RLS, SLO, audit), and the pattern-lifecycle verbs.

## Why this shape

**A skill is a description plus a body, and only the description does the work of getting
it invoked.** Every skill is a folder holding `SKILL.md` with two-field frontmatter —
`name:` and an imperative `description:` (`skills/cto-mode/SKILL.md:1-4`). The description
is what the runtime shows the agent when deciding what to load, so PF's house rule is that
it reads as "You MUST use this when…" rather than a topic label. The body is only reached
after the description has already won.

**Skills persuade; they do not enforce.** Six PF-core skill names are *also* gate ids
(C-9) — `heavy-read-dispatch`, `gate-3-production-check`, `seven-validation-questions`,
`parallel-reconciliation`, `find-similar-implementations`, `regression-scope` — and the
two objects are independent: the gate lives in `docs/catalog/hard-gates.json` and fires
from `hooks/pre-tool-use`, the skill is markdown the agent may or may not load. Rewriting
the skill changes advice; it does not change what gets denied.

**Four of these skills name paths that do not exist here.** `fix-time-hash-check`,
`implementation-decision-log`, `proposing-patterns` and `ratify-pattern` target
`docs/STACK-PATTERNS.md`, `docs/IMPLEMENTATION-DECISIONS.md` and `docs/pattern-proposals/`
— ghost in this repo, live in consumer projects. That is intended: this repo is the
factory, not a product instance.

## Shape

- 38 skill folders under `skills/`; the census splits them 24 PF-original / 14 SP-inherited.
- Frontmatter contract: `name` + `description` only (`skills/cto-mode/SKILL.md:1-4`) —
  note agents (C5) add a third key, `model:`, and skills do not.
- Entry discipline: `cto-mode` -> `cycle-selection` -> `tier-selection`, the order root
  `CLAUDE.md` and the bootstrap skill both assert.
- `configure-project-gates` is filed under C7, not here — it owns the gate activation verb.
- `using-production-framework` is filed under C1 — it is the bootstrap payload.
- **The 24/14 split is inferred, not diffed** (slice-0 Q-4, unresolved). Git cannot settle
  it either: the fork commit `8ee47f0` (2026-04-30) *created* both the SP twins and at
  least 11 PF-original skills (`audit-trail`, `find-similar-implementations`,
  `fix-time-hash-check`, `implementation-decision-log`, `proposing-patterns`,
  `ratify-pattern`, `regression-scope`, `seven-validation-questions`, `slo-sli-contracts`,
  `tenant-isolation`, `writing-handover` all show `8ee47f0` as last touch), so
  "last touched at the fork" does not discriminate provenance here.

## Connected to

- **owns:** the 24 `skill:*` rows marked `pf-core` in the census (minus
  `configure-project-gates` -> C7 and `using-production-framework` -> C1)
- **owned-by:** `skill:cto-mode` in practice — it is the router the other skills hang off.
- **joins:** `gates` (C7) — six shared names, zero shared mechanism · `agents` (C5) invoke
  skills by name in their bodies · `templates-and-onboarding` (C9) ships the artifacts
  several skills write into · `hooks/pre-tool-use:550` logs Skill invocations
- **looks-like-but-is-not:** `skills-sp-inherited` (C4) — same folder, different provenance
  and universe. And a **gate of the same name** (C-9): the single most expensive confusion
  in this repo.

## If you change this

- **Hits:** rewriting a `description:` hits invocation rate directly — this is the field
  that determines whether the skill ever loads, and PF's own rule (root `CLAUDE.md:59`
  PR checklist) demands before/after eval evidence for exactly this reason. Adding a
  `production-framework:<name>` reference with no matching `skills/<name>/` folder hits
  CI: `scripts/structural-check.sh:98` fails the cross-reference lint.
- **Does not hit:** **enforcement.** The obvious wrong next noun is
  `docs/catalog/hard-gates.json` — editing `skills/regression-scope/SKILL.md` does not
  touch the `regression-scope` gate, its severity, or its bypass. Nor does it hit
  `.framework-state/active-gates.yaml`: a skill cannot activate or deactivate itself.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code Skill tool | reads `description:` to route, then the body |
| `hooks/session-start` | injects one skill body only (`using-production-framework`) |
| `hooks/pre-tool-use` | logs Skill invocations, updates the tier timestamp (`:550`) |
| `scripts/structural-check.sh` | cross-reference lint on `production-framework:<name>` |
| Humans | author; PR checklist requires SP or Anthropic citation per skill |

## See

- Source: `skills/`
