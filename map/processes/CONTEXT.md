# processes/ — the verb shelf

**Reads:** [../CLAUDE.md](../CLAUDE.md) and the question *how does X actually run?*
**Does:** answers it with one card — Input, Movement, Output, cited to `path:line`.
**Writes:** nothing outside this folder. **Human checks:** that every card marked
`verified` carries a date, a commit, and a citation on every numbered step.

## What a process card is

A `process-card` — node type 3 in [../_meta/schema.md](../_meta/schema.md) — is one
**movement**: a trigger, an owning file in the subject tree that executes it, and an output
something else consumes. Cards are instantiated by copying
[../_templates/process.md](../_templates/process.md), never authored from a blank page
(invariant 10).

The nouns live in [../objects/](../objects/CONTEXT.md). **A process card never re-describes
a noun.** `consumes:` and `produces:` are links to cluster cards or `noun-id`s in
[../objects/_index.md](../objects/_index.md); the card says only what the movement does to
them. If a card starts explaining what a hook *is*, the fact belongs on the C6 card.

## The closed verb set — 12 live, 1 ghost-here

| Card | Verb | Trigger | Owning file | Universe |
|---|---|---|---|---|
| [v01](v01-bootstrap-injection.md) | Bootstrap injection | SessionStart | `hooks/session-start` | live |
| [v02](v02-prompt-classification.md) | Prompt classification | UserPromptSubmit | `hooks/user-prompt-submit` | live |
| [v03](v03-gate-enforcement-pretool.md) | Gate enforcement | PreToolUse | `hooks/pre-tool-use` | live |
| [v04](v04-output-verification-subagentstop.md) | Output verification + reconciliation | SubagentStop | `hooks/subagent-stop` + `hooks/v2-6-helpers.sh` | live |
| [v05](v05-migration-dry-apply.md) | Migration dry-apply | PostToolUse | `hooks/post-tool-use` | live, dormant here |
| [v06](v06-stop-digest-escalation.md) | Stop digest + feedback escalation | Stop | `hooks/stop` | live |
| [v07](v07-subagent-dispatch.md) | Sub-agent dispatch | CTO decision | `skills/cto-mode/` to `agents/*.md` | live |
| [v08](v08-feedback-ingestion.md) | Feedback ingestion | human/agent write | `docs/FEEDBACK.md` (sink only) | live, half-verb |
| [v09](v09-gate-reconfiguration.md) | Gate re-configuration | 4 re-run triggers | `skills/configure-project-gates/` | live |
| [v10](v10-release-version-bump.md) | Release / version bump | human-run | `scripts/bump-version.sh` | live |
| [v11](v11-ci-verification.md) | CI verification | push / PR | `.github/workflows/ci.yml` | live |
| [v12](v12-plugin-install-host-sync.md) | Plugin install / host sync | human-run | `.claude-plugin/` + `scripts/sync-to-codex-plugin.sh` | mixed |
| [v13](v13-pattern-propose-ratify.md) | Pattern propose to ratify | user-gated | `skills/proposing-patterns/` to `skills/ratify-pattern/` | **ghost-here / live-downstream** |

## The rule: only movements that actually run

**A verb with no owning file in the subject tree is not a process card.** This shelf is
closed at 13. Do not invent a 14th because a skill *describes* a workflow — a skill body is
a noun on the C3 shelf until some file executes it on a trigger.

Three shapes that look like verbs and are not:

- **A gate.** `worktree-preflight` is a branch inside [v03](v03-gate-enforcement-pretool.md),
  not a movement of its own. All 47 gate ids resolve to one of v03, v04, v05, v06.
- **A skill nobody triggers.** `writing-handover` and `parallel-reconciliation` prescribe
  movements; only the second has a hook that fires on it (inside v04). The first is a noun.
- **A cycle or phase.** The 8 cycles are branches of [v07](v07-subagent-dispatch.md). Eight
  more cards would be eight copies of one movement.

Two cards are honestly incomplete rather than absent. [v08](v08-feedback-ingestion.md) is a
**half-verb** — its authoring half is owned by a user-level skill outside this repo, named
on the card. [v13](v13-pattern-propose-ratify.md) is **ghost-here** — both of its target
paths are absent from this repo and instantiate downstream. Deleting either would hide a
real movement; marking either `live` would be false.

## Rules for a card

- **Cite, do not copy.** Every numbered step carries a `path:line`. A card that reproduces
  a hook's logic has become a second spec.
- **First-order waterfalls only.** `If you change this` names what the change hits
  directly. Second-order effects belong in slice 4's `effects/`.
- **`Does not hit` is required.** Name the obvious next noun that is the *wrong* one.
- **`verified` needs date + commit + citations.** `stub` is the honest default; `stale` is
  an allowed resting state. See [../_meta/schema.md](../_meta/schema.md).

## Reading discipline

Open the catalog, then one card. **Do not read the shelf.** A movement that needs three
cards to explain has been split wrong — report it rather than reading wider.

Cards are stamped against commit `f6866c6`, 2026-08-16. Line numbers are the drift-prone
part: when a citation no longer lands on the quoted construct, the card is `stale`, and the
subject tree wins.
