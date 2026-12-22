---
type: object
cluster: C9
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: templates/
---

# Templates and onboarding

The five stamps this repo ships *out* to consumer projects, plus the two guides that walk a
human through installing them greenfield or retrofitting them brownfield.

## Why this shape

**This cluster is the factory floor, not the product.** Everything under `templates/` is a
blank that instantiates somewhere else; the framework repo itself deliberately does not
instantiate most of them. `templates/PROJECT-PLAN.template.md` (1643 B) is the stamp,
`docs/PROJECT-PLAN.md` (502 lines) is *this repo's own* filled-in instance — same product
name, opposite roles (C-11). For `STACK-PATTERNS` only the stamp exists here: the instance
`docs/STACK-PATTERNS.md` is ghost-here / live-downstream, and creating it to satisfy a
skill would be the wrong move.

The size ordering tells you where the leverage is: `STACK-PATTERNS.template.md` is 30 KB
against PROJECT-PLAN's 1.6 KB. The plan template is a skeleton the project fills; the
stack-patterns template is a body of prescriptions the project prunes.

Onboarding splits by starting condition rather than by role, because the hard part differs:
greenfield is 11 numbered steps ending in a worked feature (`docs/onboarding-greenfield.md:126`),
brownfield is five "what if my project already has X" collisions
(`docs/onboarding-brownfield.md:44`, `:48`, `:52`) plus an explicit "when NOT to retrofit"
(`:56`).

## Shape

- `templates/CONFIG.template.yaml` — 1561 B; keys `file_paths:` (`:11`),
  `trigger_path_overrides:` (`:19`), `worktree:` (`:27`), `qa_cadence:` (`:33`). Read back
  by `scripts/structural-check.sh:65-72` — out of a project-root `CONFIG.yaml`, not this stamp.
- `templates/PROJECT-PLAN.template.md` — 1643 B; the blank twin of `docs/PROJECT-PLAN.md`.
- `templates/STACK-PATTERNS.template.md` — 30330 B / 417 lines; the largest template; also
  the file whose modification is one of the gate re-run triggers (`CLAUDE.md:237`).
- `templates/pattern-proposal.template.md` — 6648 B; stamps into `docs/pattern-proposals/`,
  ghost here.
- `templates/revert-pattern.template.sh` — 5500 B; the only executable stamp.
- `docs/onboarding-greenfield.md` — 222 lines, 11 sections + a `## Provenance` note (`:220`).
- `docs/onboarding-brownfield.md` — 59 lines, retrofit steps at `:26`.

## Connected to

- **owns:** the 5 `template:*` census rows · `doc:docs/onboarding-greenfield.md` ·
  `doc:docs/onboarding-brownfield.md` · `ghost:docs/pattern-proposals/` ·
  `ghost:docs/STACK-PATTERNS.md`
- **owned-by:** nothing in this repo — the consumers are downstream projects.
- **joins:** `skills-pf-core` (C3) — `proposing-patterns` and `ratify-pattern` write the
  proposal stamp; `configure-project-gates` (C7) reads a project's STACK-PATTERNS to pick
  stack-conditional gates · `feedback-flywheel` (C12) holds the *instance* twin
- **looks-like-but-is-not:** `docs/PROJECT-PLAN.md` (C12) — the instance, not the stamp
  (C-11). Editing one never edits the other. Also not `map/_templates/` — those are ICM
  card templates, a different factory entirely.

## If you change this

- **Hits:** editing `templates/STACK-PATTERNS.template.md` hits the gate re-run trigger
  (`CLAUDE.md:237`) — `configure-project-gates` fires again on the next qualifying session.
  Renaming the `file_paths.project_plan` key hits `scripts/structural-check.sh:65-72`, which
  greps that exact key out of a project-root `CONFIG.yaml` to locate the plan (falling back
  to `docs/PROJECT-PLAN.md`).
  Editing either onboarding guide hits new adopters only.
- **Does not hit:** **this repo's own behaviour.** The obvious wrong next noun is
  `docs/PROJECT-PLAN.md` — editing the template does not retro-fit the instance, here or
  in any project already onboarded. Templates are stamps, not live links; there is no
  re-stamp mechanism.

## Surfaces

| Surface | Role |
|---|---|
| Consumer projects | copy the stamps at install time |
| `skill:proposing-patterns` / `ratify-pattern` | write and merge the proposal stamp |
| `skill:configure-project-gates` | reads the project's STACK-PATTERNS instance |
| `scripts/structural-check.sh` | greps `CONFIG.yaml file_paths.project_plan` (`:65-72`) |
| Humans | follow the two onboarding guides |

## Known drift — the re-run trigger names a file that does not exist

Root `CLAUDE.md:237` names `templates/STACK-PATTERNS.template.md` as re-run trigger 4; the
skill that performs the re-run names `templates/STACK-PATTERNS.md`
(`skills/configure-project-gates/SKILL.md:28`, and again at `:92` — those two lines only;
`:101` names a bare `STACK-PATTERNS`, not the `templates/` path). Only the stamp exists here
— `templates/` holds five files and none of them is `STACK-PATTERNS.md`. The two
surfaces disagree about which file an editor must touch to arm that trigger. Found while
writing the slice-4 index, 2026-08-16 against `f6866c6`; recorded, not corrected — the
subject tree is the source of truth and this map never edits it.

## See

- Source: `templates/`, `docs/onboarding-greenfield.md`, `docs/onboarding-brownfield.md`
