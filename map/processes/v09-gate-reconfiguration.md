---
type: process
cluster: C7
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [shelf:docs/catalog, template:STACK-PATTERNS.template.md, doc:docs/FEEDBACK.md, user-stated priorities]
produces: [state:active-gates.yaml, file:CLAUDE.md - the Active Gates section, a first-run report to the user]
---

# v09 — Gate re-configuration

The 47-gate catalog is scored against one project's signals and reduced to the set that
actually fires there.

## Input → Movement → Output

**Input:** the catalog at `docs/catalog/hard-gates.json`, the project's stack contract,
accumulated feedback, observed pain and user priorities. **Movement:**
`skills/configure-project-gates/SKILL.md` scores each of the 25 configurable gates and sorts
them into block, warn and dormant tiers. **Output:** three artifacts — the yaml the hook
reads, the `## Active Gates` summary in the project's `CLAUDE.md`, and a report explaining
what activated and why.

## Why this shape

**Without this movement the framework has two failure modes and no third option**
(`skills/configure-project-gates/SKILL.md:18`): every gate fires everywhere, producing
bypass fatigue, or the skill-body gates are read and ignored. Selection is the deliberation
layer that makes a gate's absence a decision rather than an oversight.

The two-output split is deliberate and is collision C-2. The **yaml is the sole master** —
the hook reads it on every PreToolUse (`hooks/pre-tool-use:34`) — and the `CLAUDE.md` section
is a generated human summary. Editing the summary changes nothing. The yaml also never
enumerates the dormant stack-conditional set; only the catalog does.

The parse strategy is a zero-dependency constraint, not a style choice: `id:` is the record
separator and fields come out via grep plus bash parameter substitution, because the hooks
ship without `jq` (`skills/configure-project-gates/SKILL.md:222`).

## Steps

1. Fire on any of four automatic triggers — no `## Active Gates` section
   (`skills/configure-project-gates/SKILL.md:24`); its `last_configured:` older than
   `docs/FEEDBACK.md` (`:25`); the yaml missing (`:26`) or older than 14 days (`:27`); or
   STACK-PATTERNS modified (`:28`) — but that line names `templates/STACK-PATTERNS.md`,
   which does not exist here; see [C9](../objects/templates-and-onboarding/CONTEXT.md).
   Also on user invocation (`:30`).
2. Read the catalog. `docs/catalog/hard-gates.json` carries 47 ids — 12 universal, 10
   stack-conditional, 25 configurable (`:10`) — and is authoritative over the prose count of
   42 at `:404` (collision C-1).
3. Score each configurable gate against stack contract, feedback history, observed trigger
   rates and stated priorities (`:12`).
4. **Output 1** — write `.framework-state/active-gates.yaml`, the machine-readable list the
   hook reads on every PreToolUse event (`:14`).
5. **Output 2** — write the `<project-root>/CLAUDE.md` `## Active Gates` section, one line
   per gate with one citation each (`:15`); format and the managed-by marker at `:224`.
6. **Output 3** — report to the user what activated, what stayed off, and why (`:16`).
7. Stamp `last_configured:` so the next re-run trigger has something to compare against; this
   repo currently reads `2026-08-16T16:12:00Z` at `.framework-state/active-gates.yaml:7`.

## If you change this

- **Hits:** re-running rewrites both outputs, which changes which branches in
  [v03](v03-gate-enforcement-pretool.md) are live on the very next tool call — the hook reads
  the yaml fresh each time, with no restart. It also changes the `## Active Gates` section of
  the project's `CLAUDE.md`, which is hand-read by every session and sub-agent. Changing a
  gate's `enforcement_mode` from warn to block changes a nudge into a refusal.
- **Does not hit:** **`hooks/pre-tool-use`.** That is the obvious wrong next noun —
  configuration changes the *data* the enforcer reads (`hooks/pre-tool-use:34`), never its
  branches. A catalogued gate with no branch in the hook stays inert no matter how it is
  configured, and activating it produces silence rather than an error. Nor does this hit
  `docs/catalog/hard-gates.md`: selection never edits the catalog it reads.

## Surfaces

| Surface | Role |
|---|---|
| The CTO session | runs the skill; presents the first-run report |
| `docs/catalog/` (C7) | the 47-id catalog, read-only here |
| `.framework-state/active-gates.yaml` (C8) | sole master of activation |
| Project `CLAUDE.md` (C1) | generated summary section, hand-read |
| `hooks/pre-tool-use` | the only consumer of the yaml |

## See

- Objects: [gates (C7)](../objects/gates/CONTEXT.md) ·
  [framework-state (C8)](../objects/framework-state/CONTEXT.md) ·
  [entry-and-routing (C1)](../objects/entry-and-routing/CONTEXT.md) ·
  [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md)
- Source: `skills/configure-project-gates/SKILL.md` (428 lines), `docs/catalog/hard-gates.json`
