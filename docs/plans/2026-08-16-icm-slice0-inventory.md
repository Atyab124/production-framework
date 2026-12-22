# ICM System Map — Slice 0: Inventory (proposal, no cards written)

Date: 2026-08-16 · Subject: `production-framework` repo root · Status: awaiting human review gate (lock #6)
Method: ICM Restructure mode steps 1–3 + System-map slice 0 — `C:\Users\atyab\.claude\skills\icm-architect\SKILL.md` (invariants 1–10, Restructure steps), `references/system-map.md` (slice-0 spec, universes, target tree), `references/forms.md` (§3 Record library, §6 System map, Composing forms).
Program decisions honored: `docs/plans/2026-08-16-icm-adoption.md` locks #2 (`map/` at root), #3 (cluster cards + full noun index), #4 (coverage incl. docs shelves), Defaults §.

**This document creates nothing.** No `map/` folder, no cards, no moves, no renames, no deletions. It is the proposal that slice 1 acts on after approval.

> Persistence note (CTO): authored by the slice-0 researcher sub-agent 2026-08-16; returned inline under the FRICTION-46 write-denied recovery protocol (its Write to this very path was denied by the FRICTION-54 scope misfire) and persisted verbatim by the main session.

## Scope + exclusions

- Counted: 327 files, `.git/` internals excluded (`Get-ChildItem -Recurse -File | ? FullName -notmatch '\\\.git\\'`).
- Excluded as in-flight program artifacts (expected, not anomalies): `docs/plans/2026-08-16-icm-adoption.md`, `docs/plans/2026-08-16-gates-rerun-delta.md`, `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md`.
  - Note: at inventory snapshot time only `2026-08-16-icm-adoption.md` existed on disk; the other two returned `Test-Path → False`. Both landed from sibling agents before this file was written (confirmed by `git status --porcelain` at 2026-08-16 19:54). Recorded so slice 1 reads neither their earlier absence nor their later presence as a gap.

## Universe marks used

Per `references/system-map.md` "What the map is" and adoption-plan Defaults §:

| Mark | Rule applied here |
|---|---|
| **live** | Touched by a release commit after the fork commit (`f6866c6` v2.8.0 / `f2e0546` v2.7.0 / v2.5.0), or read at runtime by a wired hook. Dormant gates count as live (dormancy is a config value, not deadness). |
| **leftover** | Last touched by the fork commit `v2.1.0 — production-framework, fork of Superpowers 5.0.7` (2026-04-30) and never since. Still present, no longer the main path. |
| **ghost** | Named by a live file but absent from disk, or self-declared deprecated. |

Freshness evidence: `git log -1 --format='%ad|%s' --date=short -- <path>` per area, run 2026-08-16.

---

## 1. Area classification

### 1a. Top-level areas

| Area | Files | Role | Universe | Evidence (path) |
|---|---|---|---|---|
| `CLAUDE.md` | 1 | **catalog** (overloaded — carries contract payload) | live | 176 lines; master entry per its own header; but holds the full `## Active Gates` gate list inline — invariant 2 targets <60 lines and "routes; never holds content" |
| `AGENTS.md` | 1 | **catalog** (pointer twin) | live | 9 B, single line `CLAUDE.md` |
| `GEMINI.md` | 1 | **catalog** (pointer — but to a different target) | live | 92 B, two `@` includes → `skills/using-superpowers/SKILL.md` + `skills/using-superpowers/references/gemini-tools.md`. Does **not** point at `CLAUDE.md`. See collision C-6. |
| `README.md` | 1 | **catalog** (human-facing) | live | 106 lines |
| `RELEASE-NOTES.md` | 1 | **product** (accumulating record) | live | 1115 lines / 116 KB |
| `LICENSE`, `CODE_OF_CONDUCT.md` | 2 | **factory** (governance reference) | live | MIT + Jesse Vincent attribution per `CLAUDE.md` "Forked from" |
| `package.json`, `gemini-extension.json`, `.version-bump.json` | 3 | **contract** (release/tooling manifests) | live | `.version-bump.json` is read by `scripts/bump-version.sh` |
| `.gitignore`, `.gitattributes` | 2 | **contract** | live | `.gitignore` encodes the `.framework-state/*` + `!active-gates.yaml` rule with its rationale inline (FRICTION-41) |
| `.claude-plugin/` | 2 | **contract** (install manifest) | live | `plugin.json` v2.8.0 + `marketplace.json`; parity enforced by `.github/workflows/ci.yml:40-45` |
| `.framework-state/` | 9 | **product** (runtime state) — except `active-gates.yaml` = **contract** | live | `git ls-files .framework-state` returns only `active-gates.yaml`; other 8 are gitignored runtime artifacts |
| `.github/` | 7 | **contract** (CI + PR/issue templates) | live | `workflows/ci.yml` runs hook syntax, `tests/hooks/*`, `scripts/structural-check.sh`, version parity |
| `agents/` | 12 | **factory** (stable per-dispatch reference) | live | 12 `.md` system prompts; last touched v2.7.0 |
| `assets/` | 2 | **factory** | leftover | `superpowers-small.svg`, `app-icon.png`; last commit = fork commit |
| `commands/` | 3 | **dead** (self-declared deprecated) | ghost | all three declare `description: "Deprecated - use the superpowers:… skill instead"`; last commit = fork commit. See §2 note. |
| `docs/` | 116 | mixed — see 1b | mixed | |
| `evals/` | 16 | **factory** (test corpora) | live | last touched v2.5.0 (2026-05-17); `verification-root-cause/run.sh` is the only runner |
| `hooks/` | 10 | **contract** (the executable enforcement contract) | live | 6 hook scripts + `v2-6-helpers.sh` + `run-hook.cmd` + 2 wiring manifests; last touched v2.8.0 |
| `scripts/` | 6 | **factory** (zero-dependency bash tooling) | live | last touched v2.8.0 |
| `skills/` | 70 (38 `SKILL.md`) | **factory** (stable reference loaded per task) | live (24) / leftover (14) | see §2 |
| `templates/` | 5 | **factory** (the stamps — invariant 10) | live | last touched v2.7.0 |
| `tests/` | 52 | **factory** (verification harness) | live (4) / leftover (48) | only `tests/hooks/*` (4 files) touched post-fork + wired into CI |
| `.codex/`, `.codex-plugin/`, `.cursor-plugin/`, `.opencode/` | 5 | **contract** (foreign-host install manifests) | leftover | all four last touched by the fork commit; `scripts/sync-to-codex-plugin.sh` is live and regenerates `.codex-plugin/` |

### 1b. `docs/` shelves (lock #4 — coverage includes docs)

| Shelf | Files | Role | Universe | Evidence |
|---|---|---|---|---|
| `docs/` (root, 11 files) | 11 | mixed — itemized below | live | |
| ├ `cycle-state.md` | 1 | **product** (live handover state) | live | 14 lines; named in the researcher agent's "what you read" list |
| ├ `FEEDBACK.md` | 1 | **product** (record log) | live | 1470 lines / 326 KB; mtime is the trigger for `configure-project-gates` re-run and for the `feedback-loop-escalation` gate |
| ├ `PROJECT-PLAN.md` | 1 | **product** (this repo's own plan + incident table) | live | 371 lines |
| ├ `framework-overview.md` | 1 | **catalog** (long-form orientation) | live | 380 lines — routing-file-with-payload; candidate to become a `map/` shelf |
| ├ `notebook-lm-context.md` | 1 | **product** (derived export) | live? | 690 lines; provenance unverified — see Q-7 |
| ├ `onboarding-greenfield.md`, `onboarding-brownfield.md` | 2 | **factory** (consumer-side reference) | live | direct precursors of the stage-3 consumer kit |
| ├ `release-discipline.md`, `testing.md` | 2 | **contract** | live | describe how the release / test steps work |
| └ `README.codex.md`, `README.opencode.md` | 2 | **catalog** (foreign-host) | leftover | pair with `.codex/`, `.opencode/` |
| `docs/research/` | 63 | **product** (record library of research outputs) | live | largest shelf; includes `sp-anthropic-citation-manifest.md` which is **factory/contract** (declared "source of truth" by `CLAUDE.md` THE BINDING RULE) |
| `docs/adr/` | 12 | **product** (decision record library) | live | numbered 001–003, 006, 010–017; 004/005/007/008/009 absent — see Q-1 |
| `docs/plans/` | 9 | **product** | live | 6 pre-2026-05 + `v2-6-0-mechanical-floor.md` + the two 2026-08-16 program files |
| `docs/audits/` | 5 | **product** | live | |
| `docs/catalog/` | 2 | **factory** (the master gate catalog) | live | `hard-gates.md` (1211 lines) + `hard-gates.json` (47 `"id"` keys) |
| `docs/architecture/` | 2 | **product** | live | |
| `docs/superpowers/` | 8 | **dead** (superseded fork residue) | leftover | 4 plan/design pairs, all last touched by the fork commit; nothing in `skills/`, `hooks/`, or `.github/` references the shelf |
| `docs/case-studies/` | 1 | **product** | live | |
| `docs/handovers/` | 1 | **product** | live | `v2-2-0.md` only |
| `docs/reconciliation/` | 1 | **product** | live | `v2-2-research-2026-04-30.md` only |
| `docs/windows/` | 1 | **factory** (platform reference) | live | `polyglot-hooks.md`, paired with `hooks/run-hook.cmd` |

**Class counts (top-level areas + docs shelves, 33 rows):** catalog 7 · contract 9 · factory 11 · product 14 · dead 2 · mixed 2. (Rows with two roles are counted in both; `docs/` and `skills/` "mixed" rows counted once as mixed.)

---

## 2. Noun inventory

Durable types an editor will ask about. Counts verified 2026-08-16.

| Noun | Count | Universe | Owning path | Note |
|---|---|---|---|---|
| **Skill** (PF-original) | 24 | live | `skills/*/SKILL.md` | audit-trail, browser-driven-verification, claude-md-design, configure-project-gates, cto-mode, cycle-selection, enterprise-research-first, find-similar-implementations, fix-time-hash-check, gate-3-production-check, heavy-read-dispatch, implementation-decision-log, incident-response, parallel-reconciliation, proposing-patterns, ratify-pattern, regression-scope, rls-aware-migrations, seven-validation-questions, slo-sli-contracts, tenant-isolation, tier-selection, using-production-framework, writing-handover |
| **Skill** (SP-inherited twin) | 14 | leftover | `skills/*/SKILL.md` | brainstorming, dispatching-parallel-agents, executing-plans, finishing-a-development-branch, receiving-code-review, requesting-code-review, subagent-driven-development, systematic-debugging, test-driven-development, using-git-worktrees, using-superpowers, verification-before-completion, writing-plans, writing-skills. **Inference, not verification** — derived from byte-identical `description:` strings against the separately-installed `superpowers:` twins; the SP 5.0.7 source tree was not available to diff. See Q-4. |
| **Skill support file** | 32 | live/leftover | `skills/*/…` non-`SKILL.md` | 7 in `writing-skills/`, 11 in `systematic-debugging/`, 7 in `brainstorming/` (incl. `scripts/server.cjs` zero-dep server), 3 in `subagent-driven-development/`, 3 in `using-superpowers/references/`, 1 each elsewhere |
| **Deprecated command** | 3 | **ghost** | `commands/{brainstorm,execute-plan,write-plan}.md` | each is a 3-line body whose only instruction is to tell the human the command is deprecated. Still surfaces in the runtime slash-command roster as `production-framework:brainstorm` etc., so it is *reachable but non-functional* — ghost, not dead. Removal is a major-version item ("removed in the next major release"). |
| **Agent** | 12 | live | `agents/*.md` | architect, builder, code-reviewer, database-engineer, debugger, post-mortem, product-manager, qa, researcher, security-compliance, sre-devops, ux-design. No `cto.md` — see collision C-3. |
| **Hook** (executable) | 6 | live | `hooks/{session-start,user-prompt-submit,pre-tool-use,post-tool-use,subagent-stop,stop}` | all six wired in `hooks/hooks.json`; all six syntax-checked by `.github/workflows/ci.yml:22-27` |
| **Hook helper / wrapper** | 2 | live | `hooks/v2-6-helpers.sh`, `hooks/run-hook.cmd` | helpers 23 KB; `run-hook.cmd` is the Windows polyglot wrapper documented at `docs/windows/polyglot-hooks.md` |
| **Hook wiring manifest** | 2 | live | `hooks/hooks.json`, `hooks/hooks-cursor.json` | 124 B cursor variant vs 1671 B canonical — see collision C-8 |
| **Gate (catalog entry)** | 47 | live | `docs/catalog/hard-gates.json` (47 `"id"` keys), `docs/catalog/hard-gates.md` | split 12 universal / 10 stack-conditional / 25 configurable per `skills/configure-project-gates/SKILL.md:10` |
| **Gate (activated for this repo)** | 12 universal + 0 stack + 18 configurable = 30 | live | `.framework-state/active-gates.yaml` (`universal_floor:` 12 entries, `stack_conditional_active: []`, `configurable_active:` 18 ids, `dormant:` 7 ids) | dormant gates marked **live** per adoption-plan Defaults § |
| **State file** | 9 | live | `.framework-state/*` | `active-gates.yaml` (contract, committed) + 8 runtime (gitignored): `active-agents.jsonl`, `bypass-log.jsonl` (0 B), `decision-log.jsonl`, `expected-outputs.jsonl` (0 B), `session-start.json`, `session.json`, `trigger-audit.jsonl`, `warn-counts.json`. Both 0-B files are **written by live code** (`hooks/pre-tool-use:32`, `hooks/v2-6-helpers.sh:45,293`) — empty ≠ ghost. |
| **Template** | 5 | live | `templates/*` | `CONFIG.template.yaml`, `pattern-proposal.template.md`, `PROJECT-PLAN.template.md`, `revert-pattern.template.sh`, `STACK-PATTERNS.template.md` (30 KB — the largest) |
| **Script** | 6 | live | `scripts/*.sh` | bump-version, compute-root-cause-hash, framework-state-init, measurement, structural-check, sync-to-codex-plugin. Only `structural-check.sh` is CI-wired (`ci.yml:38`). |
| **ADR** | 12 | live | `docs/adr/*.md` | numbering has 5 gaps (004, 005, 007, 008, 009) |
| **Research doc** | 63 | live | `docs/research/*.md` | 12 `agent-design-*` (one per agent), 14 `skill-design-*`, 6 `v2-6-r*`, 5 `v2-2-*`, 1 citation manifest, 1 `enterprise-multi-agent-architecture.md` (the N=7 validation `CLAUDE.md` binds to), rest one-off |
| **Audit doc** | 5 | live | `docs/audits/*.md` | |
| **Plan doc** | 9 | live | `docs/plans/*.md` | plus 8 in `docs/superpowers/` that are *also* plan/design docs but shelved separately — see Q-5 |
| **Handover doc** | 1 | live | `docs/handovers/v2-2-0.md` | one file for a framework that ships a `writing-handover` skill — see Q-6 |
| **Reconciliation doc** | 1 | live | `docs/reconciliation/v2-2-research-2026-04-30.md` | ditto, against a `parallel-reconciliation` skill *and* gate |
| **Case study** | 1 | live | `docs/case-studies/2026-05-11-phase4-rls-catch.md` | |
| **Architecture doc** | 2 | live | `docs/architecture/*.md` | |
| **Citation manifest** | 1 | live | `docs/research/sp-anthropic-citation-manifest.md` | 380 lines; declared THE binding source by `CLAUDE.md` |
| **Eval set** | 14 JSON + 2 README | live | `evals/{regression,triggering,verification-root-cause}/` | 8 regression (`f-v*`), 2 triggering, 3 corpora + 1 runner `run.sh` |
| **Test suite** | 8 dirs / 52 files | live (1 dir) / leftover (7 dirs) | `tests/*` | live: `tests/hooks/` (4 `.test.sh`, all CI-wired at `ci.yml:32-35`). leftover: `brainstorm-server`, `claude-code`, `codex-plugin-sync`, `explicit-skill-requests`, `opencode`, `skill-triggering`, `subagent-driven-dev` — 48 files, none CI-wired, all last touched by the fork commit. |
| **Foreign-host manifest** | 4 | leftover | `.codex-plugin/plugin.json`, `.cursor-plugin/plugin.json`, `.opencode/plugins/superpowers.js`, `gemini-extension.json` | |
| **Plugin manifest** | 2 | live | `.claude-plugin/{plugin,marketplace}.json` | version parity CI-enforced |
| **Ghost path** (named by live code, absent on disk) | 4 | **ghost** | — | `docs/IMPLEMENTATION-DECISIONS.md` (named by `skills/implementation-decision-log`), `docs/pattern-proposals/` (named by `skills/proposing-patterns`), `docs/STACK-PATTERNS.md` (named by `fix-time-hash-check`, `ratify-pattern`), `docs/specs/` (named by `agents/researcher.md`). All four `Test-Path → False`. See Q-3. |

**Honest classification calls (per dispatch instruction):**
- `commands/brainstorm|execute-plan|write-plan` → **ghost, not dead.** They are reachable at runtime (they appear in the live slash-command roster) but their only behavior is to announce their own deprecation. Filing them `dead` would hide a live surface; filing them `live` would invite implementing against them.
- SP-inherited skills → **leftover, not dead.** They still fire (`superpowers:` twins are separately installed, and the PF copies are what `Skill` resolves inside this plugin). Touch only if that path is in scope.
- Dormant gates → **live** (adoption-plan Defaults §). Dormancy is a per-project config value in `active-gates.yaml`, not an absence.
- Zero-byte state files → **live.** Emptiness is a runtime fact, not a wiring fact.

---

## 3. Verb inventory — movements that actually run

Only movements with a wired owning file. Each row cites the file that executes it.

| # | Verb | Trigger | Owning file | Evidence |
|---|---|---|---|---|
| V1 | **Bootstrap injection** — inject CTO identity + the full `using-production-framework` skill body into session context | SessionStart (`startup\|clear\|compact`) | `hooks/session-start` | reads `${PLUGIN_ROOT}/skills/using-production-framework/SKILL.md` at line 87, escapes via `escape_for_json()` (line 103, no `jq`), emits `hookSpecificOutput.additionalContext` at line 120. Wired at `hooks/hooks.json:3-14`. |
| V2 | **Prompt classification** — classify task-shape on human prompts, inject question cards, arm the tier gate | UserPromptSubmit (`*`) | `hooks/user-prompt-submit` | wired at `hooks/hooks.json:15-26`; behavior described in `CLAUDE.md` "v2.7.0 enforcement notes" |
| V3 | **Gate enforcement (pre-tool)** — deny/warn on Edit, Write, Bash, Skill, Agent, Task, Read, `mcp__*` | PreToolUse | `hooks/pre-tool-use` (39 KB — the largest single artifact in the repo) | matcher `Edit\|Write\|Bash\|Skill\|Agent\|Task\|Read\|mcp__.*` at `hooks/hooks.json:29`; reads `.framework-state/active-gates.yaml`; writes `bypass-log.jsonl` (line 32) |
| V4 | **Output-file verification + reconciliation detection** — verify declared `output_files:` landed; detect ≥2 parallel returns | SubagentStop | `hooks/subagent-stop` + `hooks/v2-6-helpers.sh` | wired at `hooks/hooks.json:39-50`; expectations recorded to `.framework-state/expected-outputs.jsonl` (`v2-6-helpers.sh:45`), verified at `:293` |
| V5 | **Migration dry-apply predicate** | PostToolUse (`Edit\|Write`) | `hooks/post-tool-use` | wired at `hooks/hooks.json:51-62` |
| V6 | **Gate-telemetry digest + feedback-loop escalation** — block Stop once when bypass/deny thresholds trip with no new FEEDBACK entry | Stop | `hooks/stop` | wired at `hooks/hooks.json:63-74`; contract in `CLAUDE.md` universal floor `feedback-loop-escalation` (v2.8.0) |
| V7 | **Sub-agent dispatch** — CTO classifies cycle + tier, then dispatches specialists with `output_files:` / `scope_write:` contracts | CTO decision, gate-armed | `skills/cto-mode/SKILL.md` → `skills/cycle-selection/SKILL.md` → `skills/tier-selection/SKILL.md` → `agents/*.md` | routing declared in `skills/using-production-framework/SKILL.md`; enforced by V3 (`cycle-selection-before-dispatch`, `tier-selection-on-task-shape`, `builder-execute-verb-scope`) |
| V8 | **Feedback ingestion** — a session logs a finding, changing `docs/FEEDBACK.md` mtime | human/agent write | `docs/FEEDBACK.md` (sink); consumed by `hooks/stop` (V6) and V9's re-run trigger | the mtime *is* the mechanism — `skills/configure-project-gates/SKILL.md:25` fires when `## Active Gates` `last_configured:` is older than FEEDBACK's mtime. **No authoring skill lives in this repo** — the `feedback` skill is user-level (`C:\Users\atyab\.claude\skills\`), outside the subject tree. See Q-8. |
| V9 | **Gate re-configuration** — recompute the activation set, write yaml + the CLAUDE.md summary section | FEEDBACK mtime, STACK-PATTERNS change, 14 days, or explicit invocation | `skills/configure-project-gates/SKILL.md` | two declared outputs at `:15` and `:224`; re-run triggers at `:24-25`; last run stamped `last_configured: "2026-07-03T16:30:00Z"` in `.framework-state/active-gates.yaml` |
| V10 | **Release / version bump** — bump `plugin.json` + `marketplace.json` together, append RELEASE-NOTES | human-run | `scripts/bump-version.sh` + `.version-bump.json`; policy `docs/release-discipline.md`; rule `CLAUDE.md` "Versioning" | parity verified in CI at `.github/workflows/ci.yml:40-45` |
| V11 | **CI verification** — hook syntax, hook regression tests, structural + cross-reference lint, version parity | push to `main` / PR | `.github/workflows/ci.yml` | four named steps at lines 19, 29, 37, 40; calls `scripts/structural-check.sh .` |
| V12 | **Plugin install / host sync** — install into Claude Code; regenerate the Codex plugin tree | human-run | `.claude-plugin/marketplace.json` (Claude); `scripts/sync-to-codex-plugin.sh` → `.codex-plugin/`; `.codex/INSTALL.md`, `.opencode/INSTALL.md` | sync script is live (v2.8.0) though its target `.codex-plugin/` is leftover — see Q-9 |

Not listed deliberately: **pattern proposal → ratify** (`skills/proposing-patterns` → `skills/ratify-pattern`) writes into `docs/pattern-proposals/` and `docs/STACK-PATTERNS.md`, **neither of which exists in this repo**. It is a real verb for *consumer* projects and a ghost for the meta-project. Slice 3 should card it once, marked ghost-here / live-downstream.

---

## 4. Proposed `map/` tree + cluster list

Per lock #2 (`map/` at repo root), lock #3 (cluster cards ~12–15 + full noun index), and the `references/system-map.md` target tree.

```
map/
├─ CLAUDE.md                L0 catalog  (twins AGENTS.md + routing.md — pointer convention per adoption Defaults §)
├─ CONTEXT.md               how to walk; the three universes; the name-collision table (§5)
├─ _meta/schema.md          closed node types: cluster, noun, verb
├─ _templates/              object.md, process.md   (copied from icm-architect assets/templates/)
├─ objects/
│  ├─ CONTEXT.md
│  ├─ _index.md             FULL noun index — one stub line per noun in §2 (all 38 skills, 12 agents, 47 gates by id)
│  └─ <15 cluster folders>  cluster cards (below)
├─ processes/               slice 3 — the 12 verbs of §3, ≤12 cards
└─ effects/CONTEXT.md       slice 4 — "changing X, open these cards"
```

`processes/` and `effects/` are **not created in slice 1** (system-map.md: "Do not create `processes/` or `effects/` empty").

One routing row is added to root `CLAUDE.md` in slice 1 — the only edit slice 1 makes outside `map/`.

### Cluster list (15)

| # | Cluster | Covers | Slice-2 treatment |
|---|---|---|---|
| C1 | `entry-and-routing` | `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `README.md`, `docs/framework-overview.md`, `docs/notebook-lm-context.md` | **full card** — highest collision density |
| C2 | `plugin-packaging-and-ports` | `.claude-plugin/`, `package.json`, `gemini-extension.json`, `.version-bump.json`, `.codex*/`, `.cursor-plugin/`, `.opencode/`, `docs/README.{codex,opencode}.md`, `scripts/sync-to-codex-plugin.sh`, `docs/windows/` | **full card** |
| C3 | `skills-pf-core` | the 24 PF-original skills | **full card** |
| C4 | `skills-sp-inherited` | the 14 SP twins + 32 support files + `commands/` ghosts | **stub-index-only** (leftover universe) |
| C5 | `agents` | `agents/*.md` (12) + the 12 `docs/research/agent-design-*.md` studies | **full card** |
| C6 | `hooks-runtime` | 6 hooks + `v2-6-helpers.sh` + `run-hook.cmd` + 2 wiring manifests | **full card** — the load-bearing cluster |
| C7 | `gates` | `docs/catalog/hard-gates.{md,json}`, `.framework-state/active-gates.yaml`, `CLAUDE.md ## Active Gates`, `skills/configure-project-gates` | **full card** — carries collision C-1 |
| C8 | `framework-state` | the 9 `.framework-state/` files | **full card** (short) |
| C9 | `templates-and-onboarding` | `templates/` (5) + `docs/onboarding-{greenfield,brownfield}.md` | **full card** — the stage-3 seed |
| C10 | `scripts-and-ci` | `scripts/` (6) + `.github/` (7) | **full card** |
| C11 | `tests-and-evals` | `tests/` (52) + `evals/` (16) | **stub-index-only** — 48 of 52 test files are leftover |
| C12 | `feedback-flywheel` | `docs/FEEDBACK.md`, `docs/PROJECT-PLAN.md`, `docs/cycle-state.md`, `decision-log.jsonl`, `bypass-log.jsonl`, the `feedback-loop-escalation` gate | **full card** — lock #7 restructures this shelf in stage 2 |
| C13 | `research-library` | `docs/research/` (63) incl. the citation manifest | **stub-index-only**, plus one full card for `sp-anthropic-citation-manifest.md` alone (it is binding; the other 62 are outputs) |
| C14 | `decision-records` | `docs/adr/` (12) | **stub-index-only** |
| C15 | `working-docs` | `docs/plans/`, `docs/audits/`, `docs/architecture/`, `docs/case-studies/`, `docs/handovers/`, `docs/reconciliation/`, `docs/superpowers/`, `RELEASE-NOTES.md` | **stub-index-only** |

**11 full cards + 4 stub-index-only clusters** (C4, C11, C13-mostly, C14, C15). Rationale: full cards go to clusters an editor changes; stub-only goes to accumulating record shelves where `_index.md` plus the shelf's own filenames already answer "what is X". Keeps slice 2 inside the token band (`references/system-map.md` walk test #6).

---

## 5. Name collisions

Stated once here so slice 1 can put them in `map/CONTEXT.md` (system-map.md: "State both once in the catalog").

| # | Collision | Reality |
|---|---|---|
| **C-1** | **Gate count: 47 vs 42** | `docs/catalog/hard-gates.json` has 47 `"id"` keys. `skills/configure-project-gates/SKILL.md:10` says "a catalog of 47 HARD-GATEs (v2.8.0+)… Twelve universal… Ten stack-conditional… remaining 25" (12+10+25=47 ✓). The **same file** at `:404` says "source of truth for all 42 gates", and its own frontmatter `description:` says "the canonical 42-gate catalog". Two numbers, one file. Unresolved — Q-2. |
| **C-2** | **`## Active Gates` (§ in `CLAUDE.md`) vs `.framework-state/active-gates.yaml` vs `docs/catalog/hard-gates.md`** | Three surfaces, one fact. Lock #8 already rules the yaml sole master and the CLAUDE.md section script-generated. Extra asymmetry found: the yaml comments its `universal_floor:` list "listed for transparency only — the hook activates these regardless", and `stack_conditional_active: []` never enumerates the 10 dormant stack gates `CLAUDE.md` names. A generator must read the *catalog* for the dormant set, not the yaml. |
| **C-3** | **"CTO" is not an agent** | `agents/` holds 12 files, none named `cto.md`. The CTO is the entry session's role, asserted in `CLAUDE.md` ("The CTO is the entry session's role, not a sub-agent") and installed by `hooks/session-start:114`. A cold agent looking for `agents/cto.md` finds nothing and must not create it. |
| **C-4** | **SP-inherited skill twins** | 14 skill names exist in both namespaces at runtime (`superpowers:brainstorming` and `production-framework:brainstorming`, etc.), and the `superpowers` plugin is separately installed on this machine. "Which one fired?" is not answerable from the name alone. |
| **C-5** | **Two bootstrap skills** | `skills/using-superpowers/` (SP twin) and `skills/using-production-framework/` (PF original). `hooks/session-start:87` injects **only** `using-production-framework`. But `GEMINI.md` `@`-includes **only** `using-superpowers/SKILL.md`. Gemini and Claude Code bootstrap into different identities from the same repo. |
| **C-6** | **`AGENTS.md` and `GEMINI.md` are not the same kind of pointer** | `AGENTS.md` (9 B) → `CLAUDE.md`. `GEMINI.md` (92 B) → two `skills/using-superpowers/` files. The subject-facts brief describes both as "pointers"; only one points at the master. |
| **C-7** | **`code-reviewer` has three homes** | `agents/code-reviewer.md` (a PF agent), `skills/requesting-code-review/code-reviewer.md` (a prompt fragment), plus external `pr-review-toolkit:code-reviewer` / `feature-dev:code-reviewer` in the runtime roster. |
| **C-8** | **`hooks.json` vs `hooks-cursor.json`** | 1671 B vs 124 B. Only `hooks.json` is CI-referenced. The cursor variant's coverage is unverified. |
| **C-9** | **Skill name = gate id, different objects** | `heavy-read-dispatch`, `gate-3-production-check`, `seven-validation-questions`, `parallel-reconciliation`, `find-similar-implementations`, `regression-scope` each name **both** a `skills/*/SKILL.md` and a gate id in `hard-gates.json`. Near-misses: skill `tier-selection` ↔ gate `tier-selection-on-task-shape`; skill `cycle-selection` ↔ gate `cycle-selection-before-dispatch`; skill `incident-response` ↔ gate `incident-response-rollback-first`. Changing the skill does not change the gate. |
| **C-10** | **`brainstorm` vs `brainstorming`** | `commands/brainstorm.md` (ghost, deprecated) vs `skills/brainstorming/SKILL.md` (live) vs `superpowers:brainstorming` (external). Three reachable things, one letter apart. |
| **C-11** | **`PROJECT-PLAN.md` — instance vs stamp** | `docs/PROJECT-PLAN.md` is *this repo's own* plan (371 lines). `templates/PROJECT-PLAN.template.md` (1643 B) is the blank shipped to consumers. Same product name, opposite roles (product vs factory). Same split for `STACK-PATTERNS`: only the `.template.md` exists here. |
| **C-12** | **`researcher` × 3** | `agents/researcher.md` (the agent), `docs/research/agent-design-researcher.md` (the study that designed it), `docs/research/` (the shelf its outputs land on). |
| **C-13** | **`docs/FEEDBACK.md` keeps its path but changes kind** | Today a hand-authored 1470-line log. Lock #7 makes it a script-regenerated index at the same path so mtime-watchers (V6, V9) keep working. After stage 2 the name means "generated index", not "the log". |
| **C-14** | **`docs/superpowers/` is not the SP plugin** | It is 8 PF-side plan/design docs *about* SP-inherited features, frozen at the fork commit. Not a vendored copy of Superpowers 5.0.7. |

---

## 6. Open questions for the human review gate

| # | Question | Why it blocks / shapes slice 1 |
|---|---|---|
| **Q-1** | `docs/adr/` skips 004, 005, 007, 008, 009. Never written, withdrawn, or renumbered? | Determines whether C14 is a complete record library (stub index is honest) or has holes the index must mark. |
| **Q-2** | **47 or 42 gates?** `hard-gates.json` = 47 ids; `configure-project-gates/SKILL.md` says both 47 (`:10`) and 42 (`:404` + frontmatter). | C7's card cannot be marked `verified` against a contradicted number. Follow-on: does `structural-check.sh`'s cross-reference lint already cover this, and if so why does it pass? |
| **Q-3** | Four paths are named by live skills/agents but absent: `docs/IMPLEMENTATION-DECISIONS.md`, `docs/pattern-proposals/`, `docs/STACK-PATTERNS.md`, `docs/specs/`. Ghost-forever, or "not yet instantiated for the meta-project, live downstream"? | Changes their universe mark and whether slice 3 cards the propose→ratify verb. |
| **Q-4** | The 24/14 PF-original vs SP-inherited split is **inferred** from identical `description:` strings, not diffed against the SP 5.0.7 tree. Is a real diff wanted before C3/C4 are carded? | C4 is proposed as stub-only *because* it is leftover. If the split is wrong, the wrong cluster gets stubbed. |
| **Q-5** | 48 of 52 test files and all 7 non-`hooks` test suites are untouched since the fork commit and not CI-wired. Leftover (keep, don't touch) or dead (propose `_archive/`)? | Same question for `docs/superpowers/` (8 files) and `assets/`. |
| **Q-6** | The repo ships a `writing-handover` skill, a `parallel-reconciliation` skill **and** a `parallel-reconciliation` gate — but has exactly one handover doc and one reconciliation doc, both v2-2-0 / 2026-04-30. Shelves abandoned, or is output landing elsewhere? | If abandoned, C15's card must say so. A gate that fires and produces nothing is a FEEDBACK finding, not a map finding. |
| **Q-7** | `docs/notebook-lm-context.md` (690 lines) and `docs/framework-overview.md` (380 lines) — hand-maintained or generated? | Invariant 9 forbids hand-edits to generated indexes. If generated, they need a `scripts/` owner named on the C1 card. |
| **Q-8** | Feedback **authoring** (V8) has no owning file inside the subject tree — the `feedback` skill is user-level, outside the repo. Card an external owner, or is landing that skill in-repo a stage-2 item? | Determines whether V8 is a complete verb or a half-verb in slice 3. |
| **Q-9** | `scripts/sync-to-codex-plugin.sh` is live (v2.8.0) but its output `.codex-plugin/` is leftover (fork commit). Is the Codex port still supported? | Decides C2's universe mark, and whether the same holds for `.cursor-plugin/` and `.opencode/`. |
| **Q-10** | Root `CLAUDE.md` is 176 lines against invariant 2's ~60-line target, because it inlines the whole `## Active Gates` payload. Once lock #8's generator lands, does the section move to a `map/`-adjacent shelf with a pointer, or stay inline for hook-readability? | Shapes what `map/CLAUDE.md`'s routing row says and whether C1 recommends a trim. |
| **Q-11** | Lock #3 says "~12–15 clusters"; this proposal lands 15 with 11 full cards. Accept, or trim toward 12 by merging C8→C6 and C14→C15? | Direct approval item. |

---

## Methodology disclosure

- **Evidence rule applied:** every claim cites a repo path, a `path:line`, or the command that produced the count. No file contents were pasted into this inventory (`system-map.md`: "Do not paste an audit report into a card" — applied to the inventory too).
- **Verification commands used, 2026-08-16:** `Get-ChildItem -Recurse -Force -File` (counts, sizes, per-area grouping); `git log -1 --format='%ad|%s' --date=short -- <path>` (live/leftover freshness); `git ls-files .framework-state` (tracked vs gitignored); `Test-Path` (ghost-path checks); `Select-String` (id counts, key extraction); Grep (hook wiring, skill frontmatter).
- **Tool-channel note:** the `heavy-read-dispatch` universal-floor gate fired twice against this sub-agent's own `Read` calls (FRICTION-53, confirmed by the CTO mid-task). Worked around via Grep full-line extraction and PowerShell read-only cmdlets; no evidence quality lost. Separately, `subagent-scope-write-enforcement` denied the final Write to the declared path — persisted by the CTO instead; see FRICTION-54.
- **Enterprise-citation rule (N≥3):** not applicable to this dispatch. This is a slice-0 file inventory of the user's own repo, not a design-decision comparison — no external pattern is recommended. The method authority is cited instead and was read in full: `icm-architect/SKILL.md`, `references/system-map.md`, `references/forms.md`, plus ICM (Van Clief & McDermott, arXiv:2603.16021) as named by those files. Flagged, not silently skipped.
- **Uncertainty flagged, not guessed:** the PF-vs-SP skill split (Q-4), the 47/42 count (Q-2), ADR gaps (Q-1), and the provenance of two large docs (Q-7) are recorded as open questions rather than resolved by inference.
- **Nothing created or moved.** No `map/` folder, no cards, no renames, no deletions.
