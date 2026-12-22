#!/usr/bin/env bash
# =============================================================================
# v2.8.0 regression tests — feedback-loop-escalation (U-12).
#   T1  below threshold -> digest only, no block
#   T2  >=3 bypasses in window -> Stop blocked with triage instruction
#   T3  once-per-window: post-escalation events do NOT re-block
#   T4  FEEDBACK.md write resets the window -> no block on fresh count
#   T5  stop_hook_active:true suppresses block (loop safety, Anthropic contract)
#   T6  kill switch (.framework-state/PF_GATES_DISABLED) suppresses block
#   T7  pressure accumulates ACROSS turns within one window
#   T8  >=10 denies (zero bypasses) also escalates
# Drives the real hooks/stop with crafted .framework-state state.
# =============================================================================
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOKS_DIR="$(cd "${SCRIPT_DIR}/../../hooks" && pwd)"
STOP="$HOOKS_DIR/stop"
fail=0
pass(){ printf 'PASS  %s\n' "$1"; }
bad(){ printf 'FAIL  %s\n        out: %s\n' "$1" "$2"; fail=1; }
setup(){
  TMP=$(mktemp -d); export CLAUDE_PROJECT_DIR="$TMP"; export CLAUDE_PLUGIN_ROOT="$TMP"
  unset CURSOR_PLUGIN_ROOT COPILOT_CLI 2>/dev/null || true
  mkdir -p "$TMP/.framework-state" "$TMP/docs"; ST="$TMP/.framework-state"
  DL="$ST/decision-log.jsonl"; PF="$ST/feedback-pressure.json"
  echo "# feedback" > "$TMP/docs/FEEDBACK.md"
}
teardown(){ rm -rf "$TMP"; }
run_stop(){ printf '%s' "${1:-{\}}" | bash "$STOP" 2>/dev/null; }
bypass_line(){ printf '{"event":"pre","gate":"%s","decision":"bypass"}\n' "${1:-tier-selection}"; }
deny_line(){ printf '{"event":"pre","gate":"%s","decision":"deny"}\n' "${1:-tier-selection}"; }

# T1 — 2 bypasses (below threshold of 3) -> digest, no block.
setup
bypass_line >> "$DL"; bypass_line >> "$DL"
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*) bad "T1 below-threshold must NOT block" "$OUT";;
  *'PF gate digest'*) pass "T1 below threshold -> digest only";;
  *) bad "T1 expected digest" "$OUT";;
esac
teardown

# T2 — 3 bypasses in one turn -> block with triage instruction.
setup
bypass_line a >> "$DL"; bypass_line b >> "$DL"; bypass_line a >> "$DL"
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*'feedback-loop-escalation'*) pass "T2 3 bypasses -> Stop blocked (U-12)";;
  *) bad "T2 should block at 3 bypasses" "$OUT";;
esac
grep -q '"escalated":true' "$PF" || bad "T2 pressure file must record escalated:true" "$(cat "$PF" 2>/dev/null)"
teardown

# T3 — once per window: after escalation, further events do not re-block.
setup
bypass_line >> "$DL"; bypass_line >> "$DL"; bypass_line >> "$DL"
run_stop '{}' > /dev/null
bypass_line >> "$DL"
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*) bad "T3 must not re-block within same window" "$OUT";;
  *) pass "T3 once-per-window: no repeat block";;
esac
teardown

# T4 — writing FEEDBACK.md resets the window.
setup
bypass_line >> "$DL"; bypass_line >> "$DL"; bypass_line >> "$DL"
run_stop '{}' > /dev/null                      # escalates, window poisoned
sleep 1
echo "triaged" >> "$TMP/docs/FEEDBACK.md"       # mtime advances -> reset
bypass_line >> "$DL"                            # 1 bypass in NEW window
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*) bad "T4 FEEDBACK write must reset window" "$OUT";;
  *) pass "T4 FEEDBACK.md write resets pressure window";;
esac
grep -q '"bypasses":1' "$PF" || bad "T4 new window should count 1 bypass" "$(cat "$PF" 2>/dev/null)"
teardown

# T5 — stop_hook_active:true suppresses block even over threshold.
setup
bypass_line >> "$DL"; bypass_line >> "$DL"; bypass_line >> "$DL"
OUT=$(run_stop '{"stop_hook_active":true}')
case "$OUT" in
  *'"decision":"block"'*) bad "T5 stop_hook_active must suppress block" "$OUT";;
  *) pass "T5 stop_hook_active:true -> no block (loop safety)";;
esac
teardown

# T6 — kill switch suppresses block.
setup
touch "$ST/PF_GATES_DISABLED"
bypass_line >> "$DL"; bypass_line >> "$DL"; bypass_line >> "$DL"
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*) bad "T6 kill switch must suppress block" "$OUT";;
  *) pass "T6 PF_GATES_DISABLED -> no block";;
esac
teardown

# T7 — accumulation across turns within one window: 2 then 1 -> block on turn 2.
setup
bypass_line >> "$DL"; bypass_line >> "$DL"
run_stop '{}' > /dev/null
bypass_line >> "$DL"
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*) pass "T7 pressure accumulates across turns (2+1 -> block)";;
  *) bad "T7 should block on cumulative 3rd bypass" "$OUT";;
esac
teardown

# T8 — deny threshold: 10 denies, 0 bypasses -> block.
setup
i=0; while [ $i -lt 10 ]; do deny_line "g$i" >> "$DL"; i=$((i+1)); done
OUT=$(run_stop '{}')
case "$OUT" in
  *'"decision":"block"'*) pass "T8 10 denies -> Stop blocked";;
  *) bad "T8 should block at 10 denies" "$OUT";;
esac
teardown

if [ "$fail" -eq 0 ]; then printf -- '--- ALL GREEN ---\n'; else printf -- '--- FAILURES ---\n'; exit 1; fi
