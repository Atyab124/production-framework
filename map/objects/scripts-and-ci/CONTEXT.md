---
type: object
cluster: C10
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: scripts/structural-check.sh
---

# Scripts and CI

Six zero-dependency bash scripts and the `.github/` surface — the only enforcement that
runs *outside* a Claude session.

## Why this shape

**The framework that mandates out-of-session enforcement for downstream projects finally
runs its own** — `.github/workflows/ci.yml:1-5` says so explicitly. That is the load-bearing
why: hooks can be bypassed with an env var, a kill switch, or by simply not using Claude
Code. CI cannot. So the checks that must not be negotiable live here.

CI is four steps and they are ordered cheapest-first: `bash -n` syntax on all seven shell
files under `hooks/` (`:19-27`), four hook regression suites (`:29-35`), the structural
check (`:37-38`), then version parity (`:40-45`). Only `tests/hooks/` is referenced — the
other 48 test files are never run.

**Half the scripts are fork residue.** `bump-version.sh`, `compute-root-cause-hash.sh` and
`sync-to-codex-plugin.sh` were last touched by the fork commit `8ee47f0` (2026-04-30);
only `structural-check.sh` (`f6866c6`), `framework-state-init.sh` (`f2e0546`) and
`measurement.sh` (2026-05-09) have moved since. One of the six is CI-wired.

## Shape

- `scripts/structural-check.sh` — 189 lines, the only CI-wired script. Two checks:
  `check_incident_logged` (`:36`, Rule 43 carryforward from PF v1) and
  `check_cross_references` (`:98`), which asserts (a) every `production-framework:<name>`
  reference has a `skills/<name>/` or `agents/<name>.md` (`:117`), (b) the
  configure-project-gates floor count is 12 (`:125`), (c) `hard-gates.json`'s universal
  count is 12 (`:131`), (d) the gate-3 heading dimension count matches its walk rows (`:144`).
  It does **not** compare the 47/42 catalog totals — which is why C-1 survives CI.
- `scripts/framework-state-init.sh` — seeds `session.json` (`:31`), resets
  `warn-counts.json` (`:46`), resyncs `stop-digest-cursor` (`:50-51`), touches
  `bypass-log.jsonl` (`:54-56`).
- `scripts/bump-version.sh` — reads `.version-bump.json`; fork-frozen.
- `scripts/compute-root-cause-hash.sh` — the dedup hash `fix-time-hash-check` uses;
  fork-frozen.
- `scripts/measurement.sh` — trigger-rate measurement; last touched 2026-05-09.
- `scripts/sync-to-codex-plugin.sh` — 14 KB; fork-frozen (see the C2 open discrepancy).
- `.github/` — 7 files: `workflows/ci.yml`, `PULL_REQUEST_TEMPLATE.md`, `FUNDING.yml`,
  and `ISSUE_TEMPLATE/{bug_report,feature_request,platform_support}.md` + `config.yml`.
- `.gitignore` (14 lines, carries the `.framework-state` rule), `.gitattributes`.
- `docs/release-discipline.md`, `docs/testing.md` — the prose contracts for both.

## Connected to

- **owns:** the 6 `script:*` rows · `shelf:.github/` · `file:.gitignore` ·
  `file:.gitattributes` · `doc:docs/release-discipline.md` · `doc:docs/testing.md`
- **owned-by:** GitHub Actions for the CI half; nothing for the scripts half.
- **joins:** `hooks-runtime` (C6) is what CI syntax-checks and regression-tests ·
  `gates` (C7) is what the cross-reference lint partially guards ·
  `framework-state` (C8) is what `framework-state-init.sh` seeds ·
  `plugin-packaging-and-ports` (C2) is what the parity step compares ·
  `tests-and-evals` (C11) supplies the four suites CI actually runs
- **looks-like-but-is-not:** `hooks/` — also bash, also enforcement, but in-session and
  bypassable. The two layers do not share code; `structural-check.sh` is a PF v1 port
  (`:25-26`), not a hook helper.

## If you change this

- **Hits:** adding a check to `structural-check.sh` hits every push and PR immediately —
  it runs with `bash scripts/structural-check.sh .` and a non-zero exit fails the job.
  Renaming a file under `hooks/` hits `ci.yml:22-24`, which lists all seven by name.
  Adding a test under `tests/hooks/` does **not** run it: `ci.yml:32-35` names the four
  suites explicitly rather than globbing.
- **Does not hit:** **in-session enforcement.** The obvious wrong next noun is
  `.framework-state/active-gates.yaml` — CI never reads it, and a gate turned off there
  still has its structural invariants checked. Conversely, a failing CI run does not stop
  a single tool call in a live session.

## Surfaces

| Surface | Role |
|---|---|
| GitHub Actions | runs `ci.yml` on push to main and every PR |
| `scripts/framework-state-init.sh` | invoked at SessionStart to seed C8 |
| `hooks/*` | the subject of 2 of the 4 CI steps |
| Humans | PR + issue templates; `docs/release-discipline.md` |

## See

- Source: `scripts/`, `.github/`
