#!/usr/bin/env bash
# =============================================================================
# structural-check.sh — Framework-internal structural checks for PF v2
#
# v2.0 SCOPE: This is a MINIMAL port of PF v1's structural-check.sh.
# Only Rule #43 (check_incident_logged) is included in v2.0; other v1 checks
# (bloat-cap, fixture-gate, framework-health, etc.) ship with the proposing-
# patterns / ratify-pattern carryforward and may be added incrementally.
#
# USAGE:
#   bash scripts/structural-check.sh [target-dir]
#   target-dir defaults to current directory
# Exit: 0 = pass, 1 = one or more checks failed
#
# Adding checks:
#   1. Define a function check_<name>() returning 0 (pass) or 1 (fail)
#      and printing a human-readable message to stderr on failure.
#   2. Add the function name (as a string) to the CHECKS array below.
#   3. Re-run to verify.
#
# v2.0 framework checks (Rule #43 carryforward only — others scaffold for v2.1+):
#   check_incident_logged — Rule 43: incident row required when remediation-loop-count >1
#                           OR post-mortem-trigger flag exists
#
# CARRYFORWARD: function body ported verbatim from PF v1
# (production-framework/scripts/structural-check.sh:540-582).
# =============================================================================

set -euo pipefail

TARGET_DIR="${1:-.}"
FAILED=0

# ── Universal check functions ─────────────────────────────────────────────────

check_incident_logged() {
  # Rule 43: when remediation-loop-count >1 OR post-mortem trigger flag exists,
  # PROJECT-PLAN must have a new incident row with today's ISO date.
  #
  # This is the MACHINE-enforcement half of the v2 incident-loop primitive.
  # Item 41 (audit) names Rule #43 as "the most carefully engineered subsystem
  # in v1" — triple-enforced (this script + RULE(agent:deputy) + RULE(agent:post-mortem)).
  local STATE_DIR="${TARGET_DIR}/.framework-state"
  local LOOP_COUNT_FILE="${STATE_DIR}/remediation-loop-count"
  local PM_TRIGGER_FILE="${STATE_DIR}/post-mortem-trigger"

  [[ "${CHECKS_VERBOSE:-0}" == "1" ]] && echo "[structural] check_incident_logged: inspecting ${STATE_DIR}" >&2

  # Check if either trigger condition is active
  TRIGGER_ACTIVE=0
  if [ -f "$LOOP_COUNT_FILE" ]; then
    LOOP_COUNT=$(cat "$LOOP_COUNT_FILE" 2>/dev/null | tr -d '[:space:]' || echo "0")
    if [ "$LOOP_COUNT" -gt 1 ] 2>/dev/null; then
      TRIGGER_ACTIVE=1
    fi
  fi
  if [ -f "$PM_TRIGGER_FILE" ]; then
    TRIGGER_ACTIVE=1
  fi

  if [ "$TRIGGER_ACTIVE" -eq 0 ]; then
    return 0  # No trigger — check not applicable
  fi

  # Find PROJECT-PLAN.md — honor CONFIG.yaml file_paths.project_plan first (F-V5),
  # fall back to convention path docs/PROJECT-PLAN.md.
  local CLAUDE_PROJECT_DIR="${CLAUDE_PROJECT_DIR:-${TARGET_DIR}}"
  local CONFIG_FILE="${CLAUDE_PROJECT_DIR}/CONFIG.yaml"
  local PLAN_REL=""
  if [ -f "$CONFIG_FILE" ]; then
    # Match the project_plan: line under file_paths; tolerate quoted/unquoted values
    PLAN_REL=$(grep -E '^[[:space:]]+project_plan:' "$CONFIG_FILE" 2>/dev/null | head -1 | sed -E 's/^[[:space:]]+project_plan:[[:space:]]*"?([^"]+)"?[[:space:]]*$/\1/' | tr -d ' \r')
  fi
  local PLAN_FILE=""
  if [ -n "$PLAN_REL" ] && [ -f "${CLAUDE_PROJECT_DIR}/${PLAN_REL}" ]; then
    PLAN_FILE="${CLAUDE_PROJECT_DIR}/${PLAN_REL}"
  fi
  if [ -z "$PLAN_FILE" ] && [ -f "${CLAUDE_PROJECT_DIR}/docs/PROJECT-PLAN.md" ]; then
    PLAN_FILE="${CLAUDE_PROJECT_DIR}/docs/PROJECT-PLAN.md"
  fi
  if [ -z "$PLAN_FILE" ] && [ -f "${TARGET_DIR}/docs/PROJECT-PLAN.md" ]; then
    PLAN_FILE="${TARGET_DIR}/docs/PROJECT-PLAN.md"
  fi
  if [ -z "$PLAN_FILE" ]; then
    echo "[structural] FAIL check_incident_logged: remediation-loop-count >1 or post-mortem triggered but PROJECT-PLAN.md not found (checked CONFIG.yaml file_paths.project_plan + docs/PROJECT-PLAN.md). Create it with an incident row for today." >&2
    return 1
  fi

  # Check for today's ISO date in the incident table
  TODAY=$(date -u +%Y-%m-%d 2>/dev/null || date +%Y-%m-%d)
  if ! grep -q "$TODAY" "$PLAN_FILE" 2>/dev/null; then
    echo "[structural] FAIL check_incident_logged: remediation-loop or post-mortem triggered but no incident row with date ${TODAY} found in ${PLAN_FILE}. Rule 43: append an incident row before proceeding." >&2
    return 1
  fi
  return 0
}

check_cross_references() {
  # v2.7.0 (2026-07-03 audit FRICTION-43): the framework repo accumulated 11
  # drift instances (ghost skill refs, stale counts, nonexistent agents)
  # because nothing mechanically re-checked cross-file references.
  # FRAMEWORK-REPO-ONLY check: no-op unless skills/ + agents/ exist here.
  local ok=0
  [ -d "${TARGET_DIR}/skills" ] && [ -d "${TARGET_DIR}/agents" ] || return 0

  # 1. Every `production-framework:<name>` skill/agent reference resolves to a
  #    real skills/<name>/ dir, agents/<name>.md file, or known alias.
  local ref refs missing_refs=""
  refs=$(grep -rhoE 'production-framework:[a-z0-9-]+' "${TARGET_DIR}/skills" "${TARGET_DIR}/agents" 2>/dev/null | sort -u | sed 's/^production-framework://')
  while IFS= read -r ref; do
    [ -z "$ref" ] && continue
    if [ ! -d "${TARGET_DIR}/skills/${ref}" ] && [ ! -f "${TARGET_DIR}/agents/${ref}.md" ]; then
      missing_refs="${missing_refs} ${ref}"
    fi
  done <<< "$refs"
  if [ -n "$missing_refs" ]; then
    echo "[structural] FAIL check_cross_references: production-framework:<name> references with no skills/<name>/ or agents/<name>.md:${missing_refs}" >&2
    ok=1
  fi

  # 2. Universal-floor count consistency: configure-project-gates self-check
  #    must say "exactly 12" and the catalog .json must agree (v2.8.0: U-12).
  if [ -f "${TARGET_DIR}/skills/configure-project-gates/SKILL.md" ]; then
    if ! grep -q "Universal floor count is exactly 12" "${TARGET_DIR}/skills/configure-project-gates/SKILL.md"; then
      echo "[structural] FAIL check_cross_references: configure-project-gates self-check floor count != 12 (drift vs catalog)" >&2
      ok=1
    fi
  fi
  if [ -f "${TARGET_DIR}/docs/catalog/hard-gates.json" ]; then
    if ! grep -q '"universal": 12' "${TARGET_DIR}/docs/catalog/hard-gates.json"; then
      echo "[structural] FAIL check_cross_references: hard-gates.json universal count != 12" >&2
      ok=1
    fi
  fi

  # 3. gate-3 dimension-count consistency: heading count words must match the
  #    number of D-rows in the walk list.
  local g3="${TARGET_DIR}/skills/gate-3-production-check/SKILL.md"
  if [ -f "$g3" ]; then
    local drows heading_n
    drows=$(grep -cE '^[0-9]+\.[[:space:]]+D[0-9]+' "$g3" || echo 0)
    heading_n=$(grep -oE '### The ([0-9]+) Dimensions' "$g3" | grep -oE '[0-9]+' | head -1 || echo 0)
    if [ -n "$heading_n" ] && [ "$heading_n" != "$drows" ]; then
      echo "[structural] FAIL check_cross_references: gate-3 heading says ${heading_n} dimensions but walk list has ${drows} rows" >&2
      ok=1
    fi
  fi

  # 4. hooks.json must not register a hook script that doesn't exist.
  if [ -f "${TARGET_DIR}/hooks/hooks.json" ]; then
    local hook_name
    while IFS= read -r hook_name; do
      [ -z "$hook_name" ] && continue
      if [ ! -f "${TARGET_DIR}/hooks/${hook_name}" ]; then
        echo "[structural] FAIL check_cross_references: hooks.json registers '${hook_name}' but hooks/${hook_name} does not exist" >&2
        ok=1
      fi
    done <<< "$(grep -oE 'run-hook\.cmd\\?" [a-z-]+' "${TARGET_DIR}/hooks/hooks.json" 2>/dev/null | awk '{print $2}' | sort -u)"
  fi

  # 5. Catalog-TOTALS consistency (v2.9.0 — gates-rerun-delta §6.4): the lint
  #    above asserts only the 12-member universal floor, which is how the
  #    47-vs-42 total drift survived CI (FRICTION-43 promised "catalog totals"
  #    and it was never implemented). Assert:
  #      hard-gates.json "id" count
  #        == hard-gates.md "### U-/S-/C-" gate-heading count
  #        == every explicit catalog-total claim in configure-project-gates
  #           SKILL.md ("N-gate catalog" / "all N gates" /
  #           "catalog of N HARD-GATEs" / "N gate entries").
  local hg_json="${TARGET_DIR}/docs/catalog/hard-gates.json"
  local hg_md="${TARGET_DIR}/docs/catalog/hard-gates.md"
  local cpg_skill="${TARGET_DIR}/skills/configure-project-gates/SKILL.md"
  if [ -f "$hg_json" ] && [ -f "$hg_md" ]; then
    local json_ids md_heads
    json_ids=$(grep -c '"id"' "$hg_json" 2>/dev/null || true)
    md_heads=$(grep -cE '^### (U|S|C)-[0-9]+' "$hg_md" 2>/dev/null || true)
    if [ "${json_ids:-0}" != "${md_heads:-0}" ]; then
      echo "[structural] FAIL check_cross_references: hard-gates.json id count (${json_ids}) != hard-gates.md gate-heading count (${md_heads})" >&2
      ok=1
    fi
    # Claim scan (v2.9.0 QA M3): the three NORMATIVE catalog-total surfaces —
    # the catalog-coupled skill, the catalog prose itself (its "Catalog
    # total: N rows" line), and the NotebookLM context pack. NOT widened to
    # all skills ("all 6 gates" in ratify-pattern means proposal gates G1-G6)
    # and NOT to historical shelves (docs/plans, docs/research, FEEDBACK,
    # RELEASE-NOTES quote stale totals as evidence).
    local claim_file claim claims
    for claim_file in "$cpg_skill" "$hg_md" "${TARGET_DIR}/docs/notebook-lm-context.md"; do
      [ -f "$claim_file" ] || continue
      claims=$(grep -ohE '[0-9]+-gate catalog|all [0-9]+ gates|lists [0-9]+ gates|catalog of [0-9]+ HARD-GATEs|[0-9]+ gate entries|Catalog total: [0-9]+ rows' "$claim_file" 2>/dev/null | grep -oE '[0-9]+' | sort -u || true)
      while IFS= read -r claim; do
        [ -z "$claim" ] && continue
        if [ "$claim" != "${json_ids}" ]; then
          echo "[structural] FAIL check_cross_references: $(basename "$claim_file") claims a catalog total of ${claim} but hard-gates.json has ${json_ids} ids" >&2
          ok=1
        fi
      done <<< "$claims"
    done
  fi

  return $ok
}

# ── Check registry ────────────────────────────────────────────────────────────

CHECKS=(
  "check_incident_logged"
  "check_cross_references"
  # v2.1+: bloat_cap, duplicate_incident_hash, proposal_has_machine_check,
  # orphan_pattern_rows, proposal_has_revert, proposal_has_fixture, etc.
)

# ── Runner ────────────────────────────────────────────────────────────────────

echo "[structural] Running ${#CHECKS[@]} check(s) against ${TARGET_DIR}"

for CHECK in "${CHECKS[@]}"; do
  if ! $CHECK; then
    FAILED=1
  fi
done

if [ $FAILED -eq 0 ]; then
  echo "[structural] All checks PASSED"
  exit 0
else
  echo "[structural] One or more checks FAILED — see output above" >&2
  exit 1
fi
