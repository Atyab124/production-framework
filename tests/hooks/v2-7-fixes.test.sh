#!/usr/bin/env bash
# =============================================================================
# v2.7.0 regression tests — 2026-07-03 audit fixes.
#   T1/T2  FRICTION-39: U-10 verify-at-stop correlates on the stop event's
#          agent_type (stop payloads carry no subagent_type) + PROJECT_DIR paths
#   T3/T4  F-M365-6: glob scope ("src/app/**") + doubled-slash Windows paths
#          match a sub-agent's own in-scope write
#   T5     FRICTION-38: heavy-read-dispatch fires on the 4th Read (matcher now
#          routes Read); first 3 allowed
#   T6     F-M365-2: inline PF_BYPASS=tier-selection in the Bash command string
#   T7     §4.1/§14.3: non-task-shaped prompt leaves the tier gate disarmed
#   T8     FP-20: reconciliation reminder requires >=2 STARTS (single-agent
#          research sessions with stale stops never trip it)
#   T9     F-RECON-LOOP: reminder fires ONCE per wave (marker suppresses re-fire)
# Drives the real hooks with crafted .framework-state state.
# =============================================================================
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOKS_DIR="$(cd "${SCRIPT_DIR}/../../hooks" && pwd)"
PRE="$HOOKS_DIR/pre-tool-use"
SSTOP="$HOOKS_DIR/subagent-stop"
NOW=$(date +%s)
fail=0
pass(){ printf 'PASS  %s\n' "$1"; }
bad(){ printf 'FAIL  %s\n        out: %s\n' "$1" "$2"; fail=1; }
setup(){ TMP=$(mktemp -d); export CLAUDE_PROJECT_DIR="$TMP"; mkdir -p "$TMP/.framework-state"; ST="$TMP/.framework-state"; AA="$ST/active-agents.jsonl"; EO="$ST/expected-outputs.jsonl"; }
teardown(){ rm -rf "$TMP"; }
run_pre(){ printf '%s' "$1" | bash "$PRE" 2>/dev/null; }
run_sstop(){ printf '%s' "$1" | ( cd "$TMP" && bash "$SSTOP" 2>/dev/null ); }
start_line(){ printf '{"started_at":"x","started_at_epoch":%d,"subagent_type":"%s","scope_write":"%s","scope_read":"","event":"start"}\n' "$NOW" "$1" "$2"; }
stop_line(){ printf '{"completed_at":"y","completed_at_epoch":%d,"subagent_type":"unknown","agent_id":"abc","agent_type":"%s","event":"stop"}\n' "$NOW" "$1"; }
expected_line(){ printf '{"started_at":"x","started_at_epoch":%d,"subagent_type":"%s","output_files":"%s","retry_count":0,"event":"expected"}\n' "$NOW" "$1" "$2"; }
session_json(){ cat > "$ST/session.json" <<EOF
{
  "session_started_at": "2026-07-03T00:00:00Z",
  "tier_selection_invoked_at": "",
  "triage_invoked_at": "",
  "last_user_prompt_at": "2026-07-03T00:01:00Z",
  "last_prompt_task_shape": "$1",
  "read_count_current_deliverable": 0
}
EOF
}

# T1 — U-10 correlation: expected row keyed by dispatch-time subagent_type;
# stop event carries only agent_type (subagent_type absent -> "unknown").
# Missing declared file must produce decision:block.
setup
expected_line "production-framework:researcher" "docs/research/missing-file.md" >> "$EO"
OUT=$(run_sstop '{"agent_id":"a1","agent_type":"production-framework:researcher"}')
case "$OUT" in *'"decision":"block"'*) pass "T1 U-10: agent_type-correlated stop BLOCKS on missing output file";; *) bad "T1 U-10 should block (was the silent no-op)" "$OUT";; esac
teardown

# T2 — U-10 control: declared file EXISTS (project-root-relative, resolved
# against PROJECT_DIR) -> no block.
setup
mkdir -p "$TMP/docs/research"; echo hi > "$TMP/docs/research/landed.md"
expected_line "production-framework:researcher" "docs/research/landed.md" >> "$EO"
OUT=$(run_sstop '{"agent_id":"a1","agent_type":"production-framework:researcher"}')
case "$OUT" in *'"decision":"block"'*) bad "T2 U-10 control: landed file must NOT block" "$OUT";; *) pass "T2 U-10 control: landed file -> stop accepted";; esac
teardown

# T3 — glob scope: agent declared scope_write "src/app/**"; its write to a
# concrete in-scope path must be ALLOWED (was denied by grep -qF substring).
setup
start_line "general-purpose" "src/app/**" >> "$AA"
OUT=$(run_pre '{"tool_name":"Write","file_path":"src/app/embed/quick-create/page.tsx","content":"hi","agent_type":"general-purpose"}')
case "$OUT" in *'subagent-scope-write-enforcement'*) bad "T3 glob scope: in-scope write must NOT deny" "$OUT";; *) pass "T3 glob scope: src/app/** matches concrete path";; esac
teardown

# T3b — control: same glob scope, write OUTSIDE it must still DENY.
setup
start_line "general-purpose" "src/app/**" >> "$AA"
OUT=$(run_pre '{"tool_name":"Write","file_path":"supabase/migrations/999.sql","content":"hi","agent_type":"general-purpose"}')
case "$OUT" in *'subagent-scope-write-enforcement'*) pass "T3b control: out-of-scope write still DENIED";; *) bad "T3b control: out-of-scope write SHOULD deny" "$OUT";; esac
teardown

# T4 — doubled-slash Windows normalization: file path with // segments inside
# a concrete declared scope must be ALLOWED.
setup
start_line "sre-devops" "docs/ops/faisal-handoff-m365-2026-06-02.md" >> "$AA"
OUT=$(run_pre '{"tool_name":"Write","file_path":"c://Users//x//proj//docs//ops//faisal-handoff-m365-2026-06-02.md","content":"hi","agent_type":"sre-devops"}')
case "$OUT" in *'subagent-scope-write-enforcement'*) bad "T4 doubled-slash: in-scope write must NOT deny" "$OUT";; *) pass "T4 doubled-slash: normalized path matches concrete scope";; esac
teardown

# T5 — heavy-read-dispatch: 3 Reads allowed, 4th denied.
setup
session_json "true"
R='{"tool_name":"Read","file_path":"src/a.ts"}'
O1=$(run_pre "$R"); O2=$(run_pre "$R"); O3=$(run_pre "$R"); O4=$(run_pre "$R")
case "$O3" in *'"permissionDecision":"deny"'*) bad "T5: 3rd read must be allowed" "$O3";; *) : ;; esac
case "$O4" in *'heavy-read-dispatch'*) pass "T5 heavy-read: 4th main-session Read DENIED (universal floor live)";; *) bad "T5 heavy-read: 4th read SHOULD deny" "$O4";; esac
teardown

# T6 — inline PF_BYPASS=tier-selection inside the Bash command string clears
# the tier gate (task-shaped prompt, tier-selection not invoked).
setup
session_json "true"
OUT=$(run_pre '{"tool_name":"Bash","command":"PF_BYPASS=tier-selection git push origin main"}')
case "$OUT" in *'tier-selection'*'deny'*|*'"permissionDecision":"deny"'*) bad "T6 inline bypass must clear the tier gate" "$OUT";; *) pass "T6 inline PF_BYPASS in command string honored";; esac
teardown

# T6b — control: same state WITHOUT bypass -> mutating Bash denied.
setup
session_json "true"
OUT=$(run_pre '{"tool_name":"Bash","command":"git push origin main"}')
case "$OUT" in *'tier-selection'*) pass "T6b control: task-shaped + no tier-selection -> mutating Bash DENIED";; *) bad "T6b control: SHOULD deny" "$OUT";; esac
teardown

# T7 — non-task-shaped prompt (question) leaves the gate DISARMED.
setup
session_json "false"
OUT=$(run_pre '{"tool_name":"Bash","command":"git push origin main"}')
case "$OUT" in *'tier-selection'*) bad "T7: non-task prompt must NOT arm the tier gate" "$OUT";; *) pass "T7 question-shaped prompt: tier gate disarmed";; esac
teardown

# T8 — FP-20: >=2 stops but ZERO starts in window -> NO reconciliation reminder.
setup
{ stop_line "a"; stop_line "b"; } >> "$AA"
OUT=$(run_sstop '{"agent_id":"z","agent_type":"c"}')
case "$OUT" in *'parallel-reconciliation'*) bad "T8 single-agent session must not trip reconciliation" "$OUT";; *) pass "T8 FP-20: zero dispatches -> no reconciliation reminder";; esac
teardown

# T9 — F-RECON-LOOP: with 2 starts + 2 stops the reminder fires ONCE; the
# second stop in the same wave is silent.
setup
{ start_line "x" "a.md"; start_line "y" "b.md"; stop_line "x"; } >> "$AA"
OUT1=$(run_sstop '{"agent_id":"z","agent_type":"y"}')
OUT2=$(run_sstop '{"agent_id":"z2","agent_type":"y"}')
case "$OUT1" in *'parallel-reconciliation'*) : ;; *) bad "T9: first fire SHOULD inject the reminder" "$OUT1";; esac
case "$OUT2" in *'parallel-reconciliation'*) bad "T9: second fire in same wave must be SILENT" "$OUT2";; *) pass "T9 F-RECON-LOOP: reminder fires once per wave";; esac
teardown

[ "$fail" -eq 0 ] && echo "--- ALL GREEN ---" || echo "--- RED ---"
exit $fail
