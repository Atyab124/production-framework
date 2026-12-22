# How to walk this map

> **Status: map complete — slices 0-5, 2026-08-16; re-verified.** Audit trail:
> [_meta/verification-2026-08-16.md](_meta/verification-2026-08-16.md).

**Reads:** [CLAUDE.md](CLAUDE.md) and the question you were asked. **Does:** routes the
question to one cluster card, or one line in the census. **Writes:** nothing — the map is
read-only during a walk. **Human checks:** that a card cites the subject tree, and that
its date is not stale.

## The three questions this map answers

| Question | Route |
|---|---|
| *What is X?* | [CLAUDE.md](CLAUDE.md) routing table -> the cluster card. If X is not a cluster, find it in [objects/_index.md](objects/_index.md); the line names its cluster. |
| *How does X run?* | [processes/CONTEXT.md](processes/CONTEXT.md) — the closed 13-verb table -> one process card (Input -> Movement -> Output, cited per step). A noun answers *what*; only a verb card answers *how*. |
| *What else moves if I change X?* | The cluster card's **If you change this** (Hits / Does not hit), and [effects/CONTEXT.md](effects/CONTEXT.md) for the cross-cluster row naming which cards to open first. |

Two hops, maximum. If a walk needs a third, the map is wrong — split or move a file rather
than adding explanation.

**Do not slurp `objects/`.** The catalog exists so a session reads one card, not the shelf.

**The subject tree is the source of truth.** Cards cite `path` or `path:line`. If a card
and the file disagree, the file wins and the card is marked `stale`. Never edit the
subject tree to match a card.

**What `verified_against` means here.** Cards carry `verified_against: f6866c6` — they were checked against the working tree of 2026-08-16, which has since been committed intact as `7c8c015` (stage-1 closure). Line citations therefore resolve against `git show 7c8c015:<path>` and on disk; the earlier four-file dirty-tree offset (root CLAUDE.md +4 lines, FEEDBACK.md, cycle-state.md, active-gates.yaml) is resolved by that commit. Next re-verify pass re-stamps cards to the then-current SHA directly.

## The three universes

| Mark | Meaning | Rule applied here |
|---|---|---|
| **live** | In force. Implement and cite against it. | Touched by a release commit after the fork (v2.5.0 / `f2e0546` v2.7.0 / `f6866c6` v2.8.0), or read at runtime by a wired hook. |
| **leftover** | Present, no longer the main path. Touch only if that path is in scope. | Last touched by the fork commit `v2.1.0 — fork of Superpowers 5.0.7` (2026-04-30) and never since. |
| **ghost** | Named or filed, not wired. Do not implement against it. | Named by a live file but absent from disk, or self-declared deprecated. |

Three standing calls, ruled at slice 0 and binding on later slices:

- **Dormant gates are `live`.** Dormancy is a per-project value in
  `.framework-state/active-gates.yaml`, not an absence. The census carries a separate
  `active` / `dormant` mark for this repo.
- **Zero-byte state files are `live`.** Emptiness is a runtime fact, not a wiring fact.
- **The fork-frozen sets stay `leftover`** — kept, untouched, not archived: 48 of the 52
  files under `tests/`, all 8 under `docs/superpowers/`, and `assets/`.

## Name collisions

Fourteen places where one name means two things. Resolved here so no card repeats them.

| # | Collision | Reality |
|---|---|---|
| C-1 | 47 vs 42 gates | `hard-gates.json` has 47 ids (12 universal + 10 stack + 25 configurable). **47 is authoritative.** `configure-project-gates/SKILL.md` says 47 at `:10` but 42 in **three** places — frontmatter `:3`, `:63` ("~42 entries"), and `:404` — stale text in one file. Fixing two of the three leaves the collision alive. |
| C-2 | Three surfaces, one activation fact | `CLAUDE.md` `## Active Gates`, `.framework-state/active-gates.yaml`, `docs/catalog/hard-gates.md`. The yaml is sole master; the CLAUDE.md section is a generated summary. The yaml never enumerates the dormant stack set — read the catalog for it. |
| C-3 | "CTO" is not an agent | `agents/` holds 12 files, no `cto.md`. The CTO is the entry session's role, installed by `hooks/session-start`. Finding nothing is correct; do not create it. |
| C-4 | Superpowers twins | 14 skill names exist in both namespaces at runtime and the `superpowers` plugin is separately installed. "Which one fired?" is not answerable from the name. |
| C-5 | Two bootstrap skills | `hooks/session-start` injects only `using-production-framework`. `GEMINI.md` loads only `using-superpowers`. Gemini and Claude Code bootstrap into different identities from one repo. |
| C-6 | `AGENTS.md` vs `GEMINI.md` | Root `AGENTS.md` (9 B) points at `CLAUDE.md`. Root `GEMINI.md` (92 B) points at two `skills/using-superpowers/` files. Only one points at the master. |
| C-7 | `code-reviewer` x 3 | `agents/code-reviewer.md` (agent), `skills/requesting-code-review/code-reviewer.md` (prompt fragment), plus external `pr-review-toolkit:` / `feature-dev:` twins in the roster. |
| C-8 | `hooks.json` vs `hooks-cursor.json` | 1671 B vs 124 B. Only `hooks.json` is CI-referenced; the cursor variant's coverage is unverified. |
| C-9 | Skill name = gate id | `heavy-read-dispatch`, `gate-3-production-check`, `seven-validation-questions`, `parallel-reconciliation`, `find-similar-implementations`, `regression-scope`, `browser-driven-verification` name both a skill and a gate. Near-misses: skill `tier-selection` / gate `tier-selection-on-task-shape`; `cycle-selection` / `cycle-selection-before-dispatch`; `incident-response` / `incident-response-rollback-first`. **Changing the skill does not change the gate.** |
| C-10 | `brainstorm` vs `brainstorming` | `commands/brainstorm.md` (ghost, deprecated) vs `skills/brainstorming/` (leftover SP twin) vs external `superpowers:brainstorming`. Three reachable things, one letter apart. |
| C-11 | Instance vs stamp | `docs/PROJECT-PLAN.md` is this repo's own plan; `templates/PROJECT-PLAN.template.md` is the blank shipped to consumers — product vs factory. Same split for `STACK-PATTERNS`, where only the template exists here. |
| C-12 | `researcher` x 3 | `agents/researcher.md` (the agent), `docs/research/agent-design-researcher.md` (the study that designed it), `docs/research/` (the shelf its outputs land on). |
| C-13 | `docs/FEEDBACK.md` changes kind, keeps its path | Today a hand-authored log. A later stage makes it a script-regenerated index at the same path so the mtime-watchers (`hooks/stop`, `configure-project-gates`) keep working. |
| C-14 | `docs/superpowers/` is not Superpowers | 8 PF-side plan/design docs *about* SP-inherited features, frozen at the fork commit. Not a vendored copy of SP 5.0.7. |

## Ghost-here, live-downstream

`docs/IMPLEMENTATION-DECISIONS.md`, `docs/pattern-proposals/`, `docs/STACK-PATTERNS.md`
and `docs/specs/` are named by live skills and agents but absent here. Not dead wiring —
this repo is the meta-project and they instantiate in consumer projects. Do not create
them to satisfy a skill; do not delete the skill that names them.
