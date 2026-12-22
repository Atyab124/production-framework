---
type: object
cluster: C7
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: docs/catalog/hard-gates.json
---

# Gates

The 47-gate catalog in two formats, the per-project activation contract, the human-readable
mirror in root `CLAUDE.md`, and the skill that writes both.

## Why this shape

**One fact — "does this gate fire here?" — is spread across four files with different
authorities, and only one of them is read at runtime.** `docs/catalog/hard-gates.json` is
the closed catalog of gate *definitions*. `.framework-state/active-gates.yaml` is the
per-project *activation* contract and the only file `hooks/pre-tool-use:34` opens. The
`## Active Gates` section of root `CLAUDE.md` is a human summary. `hard-gates.md` is the
long-form prose the json is generated from (`docs/catalog/hard-gates.json:3`). Editing any
of the other three changes documentation, not behaviour (C-2).

The yaml is deliberately *not* self-sufficient: it lists the universal floor "for
transparency only — the hook activates these regardless"
(`.framework-state/active-gates.yaml:24-25`) and leaves `stack_conditional_active: []`
(`:43`) without ever naming the 10 dormant stack gates. Anything that needs the dormant set
must read the catalog, not the yaml.

**The 47-vs-42 split (C-1) is one stale file, and CI cannot see it.**
`docs/catalog/hard-gates.json:5` declares `"total_gates": 47` with counts 12/10/25 (`:6-10`)
and carries 47 `"id"` keys — counted, not asserted. `skills/configure-project-gates/SKILL.md:10`
agrees (47 = 12+10+25); the same file contradicts itself in **three** places — frontmatter
(`:3`), `:63` ("~42 entries", which also calls `hard-gates.md` "~1700 lines" against an
actual 1353), and `:404`. A fix that touches only two of the three leaves C-1 alive. The
cross-reference lint checks only that the *universal floor* count is 12
(`scripts/structural-check.sh:125`, `:131`) — it never compares the totals, which is why CI
passes with the contradiction in place. Slice-0 Q-2 is answered: the lint does not cover it.

## Shape

- `docs/catalog/hard-gates.json` — 952 lines, 47 ids, authoritative. Per-gate schema:
  `id`, `category`, `trigger_class`, `trigger`, `severity`, `enforcement_mode_default`,
  `max_per_session`, `justification_required`, `bypass_env`, `message`, `owner`, `source`,
  `citation` (`docs/catalog/hard-gates.json:13-29`).
- `docs/catalog/hard-gates.md` — 1353 lines, the prose source the json is generated from.
- `.framework-state/active-gates.yaml` — 185 lines; `last_configured` (`:7`),
  `universal_floor:` (`:26`), `stack_conditional_active: []` (`:43`), configurable set
  (`:45`). Committed, not gitignored (`.gitignore:13-14`).
- `CLAUDE.md:167` onwards — the generated summary, incl. bypass grammar (`:232`) and the
  re-run trigger (`:237`).
- `skills/configure-project-gates/SKILL.md` — 428 lines; writes the yaml *and* the CLAUDE.md
  section (`:3`).
- This repo's activation as of `f6866c6`: 12/12 universal, 0/10 stack-conditional,
  18/25 configurable.

## Connected to

- **owns:** all 47 `gate:*` census rows · `shelf:docs/catalog` ·
  `skill:configure-project-gates` · `state:active-gates.yaml` (jointly with C8)
- **owned-by:** `hooks/pre-tool-use` — a gate that no hook branch implements is a catalog
  entry, not an enforcement.
- **joins:** `hooks-runtime` (C6) enforces · `framework-state` (C8) stores the contract and
  the decision log · `feedback-flywheel` (C12) — FEEDBACK.md mtime is the re-run trigger ·
  `scripts/structural-check.sh` (C10) lints the floor count
- **looks-like-but-is-not:** **the nine same-named skills** (C-9). `heavy-read-dispatch`,
  `gate-3-production-check`, `seven-validation-questions`, `parallel-reconciliation`,
  `find-similar-implementations`, `regression-scope` and `browser-driven-verification` each
  name both a `skills/*/SKILL.md` and a gate id. Editing the skill does not change the gate.

## If you change this

- **Hits:** editing `.framework-state/active-gates.yaml` hits `hooks/pre-tool-use` on the
  very next tool call — this is the only edit in the cluster with immediate runtime effect.
  Changing the universal count in either the json or the skill's self-check hits
  `scripts/structural-check.sh:125`/`:131` and fails CI. Adding a gate id hits the catalog
  pair (both formats) plus whichever hook must implement it.
- **Does not hit:** **the hook's behaviour, if you edited the catalog or CLAUDE.md.** The
  obvious wrong next noun is `docs/catalog/hard-gates.md` — adding a gate there and
  regenerating the json changes nothing until a hook branch exists to enforce it. Equally,
  fixing the "42" in `configure-project-gates/SKILL.md` hits no test and no runtime path.

## Surfaces

| Surface | Role |
|---|---|
| `hooks/pre-tool-use` | reads `active-gates.yaml` on every PreToolUse (`:34`) |
| `skill:configure-project-gates` | writes the yaml + the `CLAUDE.md` section |
| `scripts/structural-check.sh` | lints the floor count only (`:125`, `:131`) |
| Humans | ratify the activation set; read the catalog |
| Sub-agents | receive gate messages verbatim as denial text |

## See

- Source: `docs/catalog/hard-gates.json` (authoritative), `docs/catalog/hard-gates.md`, `.framework-state/active-gates.yaml`, `CLAUDE.md:167`, `skills/configure-project-gates/`
