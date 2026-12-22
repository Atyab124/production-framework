#!/usr/bin/env bash
# =============================================================================
# v2.9.1 regression tests — BUG 2026-08-17 (bypass scanner substring match) +
# FRICTION-55 wrapper sub-boundary (slash-command prompts classify by body).
#
#   B1  armed tier gate: Bash heredoc whose BODY merely MENTIONS the bypass
#       token must still DENY (2.9.0 substring scan treated docs text as a
#       bypass — 2 phantom bypasses logged live, 2026-08-17)
#   B2  guard: token in assignment position at command start IS honored
#   B3  guard: token after another leading assignment IS honored
#   B4  token as a quoted ARGUMENT (commit message) must DENY
#   W1  /explain-style wrapper + interrogative args (no "?") -> question-shaped
#       (live misfire 2026-08-17: skill BODY vocabulary classified debug)
#   W2  bare slash-command (no args), body full of debug vocabulary -> false
#   W3  guard: wrapper + imperative build args -> task-shaped
#   W4  guard: wrapper + migration args -> task-shaped (armed intent outranks)
#   W5  guard: plain non-wrapper imperative prompt unchanged -> task-shaped
# =============================================================================
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOKS_DIR="$(cd "${SCRIPT_DIR}/../../hooks" && pwd)"
PRE="$HOOKS_DIR/pre-tool-use"
UPS="$HOOKS_DIR/user-prompt-submit"
fail=0
pass(){ printf 'PASS  %s\n' "$1"; }
bad(){ printf 'FAIL  %s\n        out: %s\n' "$1" "$2"; fail=1; }
setup(){ TMP=$(mktemp -d); export CLAUDE_PROJECT_DIR="$TMP"; mkdir -p "$TMP/.framework-state"; ST="$TMP/.framework-state"; }
teardown(){ rm -rf "$TMP"; }
run_pre(){ printf '%s' "$1" | bash "$PRE" 2>/dev/null; }
run_ups(){ printf '%s' "$1" | bash "$UPS" 2>/dev/null; }
session_json(){ cat > "$ST/session.json" <<EOF
{
  "session_started_at": "2026-08-17T00:00:00Z",
  "tier_selection_invoked_at": "",
  "triage_invoked_at": "",
  "last_user_prompt_at": "2026-08-17T00:01:00Z",
  "last_prompt_task_shape": "$1",
  "read_count_current_deliverable": 0
}
EOF
}
task_shape(){ grep -o '"last_prompt_task_shape"[[:space:]]*:[[:space:]]*"[^"]*"' "$ST/session.json" 2>/dev/null | sed 's/.*"\([a-z]*\)"$/\1/' || echo missing; }

# B1 — documentation text mentioning the token must NOT unlock the armed gate.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"cat >> docs/FEEDBACK.md << EOF\nthe builder used inline PF_BYPASS=tier-selection on declared paths only\nEOF\ngit add docs/FEEDBACK.md"}}')
case "$OUT" in
  *'tier-selection'*) pass "B1: token inside heredoc BODY does not unlock the armed gate";;
  *) bad "B1 BUG 2026-08-17: docs text mentioning the token slipped the armed gate" "$OUT";;
esac
teardown

# B2 — guard: assignment position at command start is the honored grammar.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"PF_BYPASS=tier-selection git add -A"}}')
case "$OUT" in
  *'tier-selection'*) bad "B2 guard: prefix-assignment bypass must be honored" "$OUT";;
  *) pass "B2 guard: assignment-position token honored";;
esac
teardown

# B3 — guard: other leading assignments may precede the token.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"GIT_AUTHOR_NAME=x PF_BYPASS=tier-selection git push origin main"}}')
case "$OUT" in
  *'tier-selection'*) bad "B3 guard: token after leading assignment must be honored" "$OUT";;
  *) pass "B3 guard: token after leading assignment honored";;
esac
teardown

# B4 — token as a quoted argument (not assignment position) must DENY.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git commit -m \"docs: the PF_BYPASS=tier-selection grammar\""}}')
case "$OUT" in
  *'tier-selection'*) pass "B4: token as quoted argument does not unlock";;
  *) bad "B4: argument-position token slipped the armed gate" "$OUT";;
esac
teardown

# W1 — slash-command wrapper, interrogative args WITHOUT "?": question-shaped.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"<command-message>explain</command-message>\n<command-name>/explain</command-name>\n<command-args>why so many rounds keep failing</command-args>\nSkill body: when something is broken or failing, use this format to explain the fix."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "false" ]; then pass "W1: /explain wrapper + interrogative args (no ?) -> question-shaped"; else bad "W1 FRICTION-55: skill-body vocabulary armed the gate (${TS})" "$TS"; fi
teardown

# W2 — bare slash-command, no args, body full of debug vocabulary: false.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"<command-message>explain</command-message>\n<command-name>/explain</command-name>\nSkill body: why did this break, what is failing, fix the errors, debug format rules."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "false" ]; then pass "W2: bare slash-command never task-shaped"; else bad "W2: bare command classified task-shaped off skill body (${TS})" "$TS"; fi
teardown

# W3 — guard: wrapper with imperative build args stays task-shaped.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"<command-message>master-plan</command-message>\n<command-name>/master-plan</command-name>\n<command-args>build the exporter module now</command-args>"}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "W3 guard: wrapper + imperative args stays task-shaped"; else bad "W3 guard: under-arming — got ${TS}" "$TS"; fi
teardown

# W4 — guard: wrapper + migration args stays armed (intent outranks).
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"<command-message>ask</command-message>\n<command-name>/ask</command-name>\n<command-args>migrate the users table to the new schema</command-args>"}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "W4 guard: wrapper + migration args stays task-shaped"; else bad "W4 guard: migration intent in args under-armed — got ${TS}" "$TS"; fi
teardown

# W5 — guard: plain imperative prompt (no wrapper) unchanged.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"Please build the ICM exporter."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "W5 guard: non-wrapper imperative unchanged"; else bad "W5 guard: regression — got ${TS}" "$TS"; fi
teardown

# P1 — QA H-2: prose prompt MENTIONING the wrapper tag + build verb must stay
# task-shaped (substring wrapper detection = B1's class, polarity-reversed).
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"The hook docs mention the <command-name> tag. Please build the exporter module now."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "P1 H-2: prose mentioning wrapper tag + build verb stays task-shaped"; else bad "P1 H-2: tier gate silently disarmed by tag mention (${TS})" "$TS"; fi
teardown

# P2 — QA H-2: same with migration intent.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"Our classifier reads <command-name> markup. Now migrate the users table to the new schema."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "P2 H-2: tag mention + migration intent stays task-shaped"; else bad "P2 H-2: migration prompt disarmed by tag mention (${TS})" "$TS"; fi
teardown

# R1 — armed gate: read command with 2>/dev/null stays fast-path legal.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"grep -r pattern src 2>/dev/null"}}')
case "$OUT" in
  *'tier-selection'*) bad "R1: 2>/dev/null must stay fast-path legal" "$OUT";;
  *) pass "R1: 2>/dev/null read stays fast-path legal";;
esac
teardown

# R2 — armed gate: stdout redirect to file is a write -> deny.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git log --oneline > out.txt"}}')
case "$OUT" in
  *'tier-selection'*) pass "R2: stdout-to-file redirect denied under arm";;
  *) bad "R2: > file write rode the read fast path" "$OUT";;
esac
teardown

# R3 — armed gate: 2>>file APPENDS STDERR TO A FILE — that is a write -> deny.
# (QA H-3: docs claimed 2>> legal; the truth is only /dev/null + 2>&1 are.)
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"grep x f 2>>err.log"}}')
case "$OUT" in
  *'tier-selection'*) pass "R3: 2>>file (stderr append to file) denied under arm";;
  *) bad "R3: 2>>file write rode the fast path" "$OUT";;
esac
teardown

# R4 — armed gate: 2>&1 merge stays fast-path legal.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git diff 2>&1"}}')
case "$OUT" in
  *'tier-selection'*) bad "R4: 2>&1 must stay fast-path legal" "$OUT";;
  *) pass "R4: 2>&1 read stays fast-path legal";;
esac
teardown

# B5 — token as UNQUOTED argument (no escaped-quote truncation in play, so
# this discriminates against the b04ec9b substring scanner where B4 could not
# — QA M-4: B4 is vacuous, kept only as a truncation-shape guard).
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git commit -m release-notes-mention-PF_BYPASS=tier-selection-in-body"}}')
case "$OUT" in
  *'tier-selection'*) pass "B5: unquoted argument-position token does not unlock";;
  *) bad "B5: argument token slipped the gate" "$OUT";;
esac
teardown

# R5 — QA N-2: single 2>file writes a file; behavior FLIPPED at 25dcb92
# (previously fast-path legal) — pinned so the flip is deliberate.
setup; session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git log --oneline 2>err.log"}}')
case "$OUT" in
  *'tier-selection'*) pass "R5 N-2: 2>file (stderr to file) denied under arm";;
  *) bad "R5 N-2: 2>file write rode the fast path" "$OUT";;
esac
teardown

if [ "$fail" = "0" ]; then echo "--- ALL GREEN ---"; else echo "--- FAILURES ---"; exit 1; fi
