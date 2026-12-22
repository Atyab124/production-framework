#!/usr/bin/env bash
# =============================================================================
# framework-state-init.sh — Initialize .framework-state/session.json on SessionStart
#
# Called from hooks/session-start at session start (and on /compact via the
# SessionStart matcher) to ensure the per-session state file exists with the
# right shape.
#
# PURPOSE:
#   Per ADR-002 D-A bundle: hooks/pre-tool-use.sh reads session.json to gate
#   Edit/Write/Bash on prerequisite skill invocation timestamps. The init
#   script bootstraps the file with empty timestamps; skill invocations
#   update it.
#
# CARRYFORWARD: scaffolding-only. PF v1 had a similar primitive in
# scripts/setup-framework-state.sh (not directly ported; v2 has different
# state shape).
# =============================================================================

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
STATE_DIR="${PROJECT_DIR}/.framework-state"
SESSION_FILE="${STATE_DIR}/session.json"

mkdir -p "${STATE_DIR}"

# Always reset session state on SessionStart (matcher fires on startup|clear|compact).
# Each /clear or /compact resets the conversation, so timestamps reset too —
# user must re-invoke tier-selection on the next task-shape prompt.
cat > "${SESSION_FILE}" <<EOF
{
  "session_started_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "tier_selection_invoked_at": "",
  "triage_invoked_at": "",
  "last_user_prompt_at": "",
  "last_prompt_task_shape": "false",
  "read_count_current_deliverable": 0
}
EOF

# v2.7.0 (2026-07-03 audit FRICTION-44): warn counts are PER-SESSION
# (warn_handle escalates on max_per_session) — reset them here. Previously they
# persisted forever, so warn-tier gates silently hardened into block-tier over
# a gate's lifetime instead of a session.
echo '{}' > "${STATE_DIR}/warn-counts.json"

# v2.7.0 (NOTE-49): reset the Stop-hook digest cursor so the first turn's
# digest covers only this session's events.
if [ -f "${STATE_DIR}/decision-log.jsonl" ]; then
  wc -l < "${STATE_DIR}/decision-log.jsonl" | tr -d '[:space:]' > "${STATE_DIR}/stop-digest-cursor" 2>/dev/null || true
fi

# Touch bypass-log if missing (append-only)
BYPASS_LOG="${STATE_DIR}/bypass-log.jsonl"
[ -f "${BYPASS_LOG}" ] || touch "${BYPASS_LOG}"

exit 0
