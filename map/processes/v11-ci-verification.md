---
type: process
cluster: C10
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [hook (all 6) + helper:v2-6-helpers.sh, shelf:tests/hooks, script:structural-check.sh, manifest:.claude-plugin/plugin.json, manifest:.claude-plugin/marketplace.json]
produces: [a pass or fail verdict on the push or PR]
---

# v11 — CI verification

Four steps on every push to `main` and every pull request: the shell parses, the hook tests
pass, the cross-references still resolve, and the two install manifests agree.

## Input → Movement → Output

**Input:** a checkout of the repo at the pushed commit. **Movement:**
`.github/workflows/ci.yml` runs one `verify` job with four sequential steps, each failing the
job on a non-zero exit. **Output:** a pass or fail verdict — the only automated gate that
lives outside a Claude session.

## Why this shape

**The framework mandates out-of-session enforcement for downstream projects, so it now runs
its own** (`.github/workflows/ci.yml:1-5`). Every other gate in this repo fires inside a
Claude Code session and can be bypassed by an env var; this one cannot.

Coverage is deliberately narrow and honest about it. `bash -n` on seven files is a *syntax*
check, not a behaviour check — it catches the class of defect that would silently disable a
hook, since a hook that fails to parse denies nothing. The four regression suites cover the
parsing and scope logic that broke before. Beyond that, the workflow does not test what the
gates decide; that is what `evals/` was built for, and no CI step runs it.

## Steps

1. Triggers: push to `main`, and every pull request (`.github/workflows/ci.yml:8-11`). One
   job, `verify`, on `ubuntu-latest` (`:13-17`).
2. **Step 1 — hook syntax.** `bash -n` over all six hooks plus `hooks/v2-6-helpers.sh`,
   `set -e` so the first failure fails the job (`:19-27`).
3. **Step 2 — hook regression tests.** Four suites: `scope-parsing.test.sh`,
   `correlation-and-scope.test.sh`, `v2-7-fixes.test.sh`,
   `feedback-loop-escalation.test.sh` (`:29-35`). These four files are the entire CI-wired
   test surface.
4. **Step 3 — structural checks.** `bash scripts/structural-check.sh .` (`:37-38`). The
   script is a minimal port of the v1 original (`scripts/structural-check.sh:5-8`), running
   `check_incident_logged` — Rule 43, ported verbatim (`:25-26`, body at `:36`) — and
   `check_cross_references`, the drift lint for ghost skill refs, stale counts and
   nonexistent agents (`:98-100`). Exit 0 passes, 1 fails (`:13`).
5. **Step 4 — version parity.** Extract `"version"` from `.claude-plugin/plugin.json` and
   `.claude-plugin/marketplace.json` and assert equality (`:40-45`). See
   [v10](v10-release-version-bump.md).

## If you change this

- **Hits:** editing any hook or `hooks/v2-6-helpers.sh` hits step 1 and step 2 on the next
  push — see [v03](v03-gate-enforcement-pretool.md) and
  [v04](v04-output-verification-subagentstop.md). Adding a check to
  `scripts/structural-check.sh` requires appending its name to the `CHECKS` array or it never
  runs (`scripts/structural-check.sh:15-19`). Bumping one install manifest without the other
  fails step 4.
- **Does not hit:** **`tests/` outside `tests/hooks/`.** That is the obvious wrong next noun
  — 48 of the 52 files under `tests/` are fork-frozen and no CI step names them, so adding a
  test there adds zero CI coverage. The same holds for `evals/`: `verification-root-cause/run.sh`
  is the only runner in the tree and no workflow step calls it. Adding a hook branch also does
  not hit the catalog — nothing here checks that `docs/catalog/hard-gates.json` and the hooks
  still agree.

## Surfaces

| Surface | Role |
|---|---|
| GitHub Actions | the only out-of-session executor |
| `hooks/` (C6) | seven shell files syntax-checked |
| `tests/hooks/` (C11) | four suites — the whole CI-wired test surface |
| `scripts/structural-check.sh` (C10) | the only CI-wired script |
| `.claude-plugin/` (C2) | two manifests compared for parity |

## See

- Objects: [scripts-and-ci (C10)](../objects/scripts-and-ci/CONTEXT.md) ·
  [tests-and-evals (C11)](../objects/tests-and-evals/CONTEXT.md) ·
  [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [plugin-packaging-and-ports (C2)](../objects/plugin-packaging-and-ports/CONTEXT.md)
- Source: `.github/workflows/ci.yml` (45 lines), `scripts/structural-check.sh` (189 lines)
