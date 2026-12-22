#!/usr/bin/env bash
# =============================================================================
# v2.9.0 gate-actor-scoping regression tests — FRICTION-52/53/54/55 misfires.
#
# The 2026-08-16 session produced 9+ live denies from three gates, every one a
# misfire (docs/plans/2026-08-16-gates-rerun-delta.md §1.3–§1.6). The prior
# suites (correlation-and-scope, scope-parsing) stayed GREEN through all of it
# because they drive FLAT synthetic payloads (agent fields top-level, no
# "tool_input" nesting, relative paths, prose-free scope lines) — a shape the
# live harness never sends (FRICTION-54 addendum #2: test-vs-shipped-path
# drift is itself the bug class). These tests drive the REAL hooks with
# REALISTIC envelopes: nested tool_input, envelope-anchored agent_id/agent_type,
# absolute doubled-separator targets, prose-tailed + bracketed scope lists.
#
#   G1/G1b  FRICTION-54 W1+W3: sub-agent Write of its OWN declared output file
#           (absolute path, doubled separators; scope recorded from a prose-
#           tailed line / a bracketed list) must be ALLOWED; bracket list is
#           parsed to "]", never to end-of-line
#   G2/G2b  FRICTION-53 / catalog U-05 "AND main_session (not sub-agent)":
#           sub-agent Reads never touch the main-session counter; main-session
#           in-tree Reads still hit the floor on the 4th
#   G3      FRICTION-52: out-of-tree Reads (harness memory, user-level skill
#           assets) never increment the deliverable counter
#   G4-G4d  FRICTION-55 T1: interrogative-lead prompts ending "?" classify
#           question-shaped even when build/debug verbs appear
#   G5/G5b  FRICTION-55 T2: the tier arm binds to the MAIN session only —
#           sub-agent tool events never evaluate against it
#   G6/G6c  FRICTION-54 W2: scope check selects ONLY the dispatching agent's
#           record (first-write claim), never the pooled union; ambiguous
#           attribution (no agent_id, >1 candidate) degrades to allow + audit
# =============================================================================
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOKS_DIR="$(cd "${SCRIPT_DIR}/../../hooks" && pwd)"
PRE="$HOOKS_DIR/pre-tool-use"
UPS="$HOOKS_DIR/user-prompt-submit"
fail=0
pass(){ printf 'PASS  %s\n' "$1"; }
bad(){ printf 'FAIL  %s\n        out: %s\n' "$1" "$2"; fail=1; }
setup(){ TMP=$(mktemp -d); export CLAUDE_PROJECT_DIR="$TMP"; mkdir -p "$TMP/.framework-state"; ST="$TMP/.framework-state"; AA="$ST/active-agents.jsonl"; }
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
read_counter(){ grep -o '"read_count_current_deliverable"[[:space:]]*:[[:space:]]*[0-9]*' "$ST/session.json" 2>/dev/null | sed 's/.*: *//' || echo 0; }
task_shape(){ grep -o '"last_prompt_task_shape"[[:space:]]*:[[:space:]]*"[^"]*"' "$ST/session.json" 2>/dev/null | sed 's/.*"\([a-z]*\)"$/\1/' || echo missing; }
# Realistic sub-agent tool event: identity in the ENVELOPE, tool args nested
# under tool_input (the shape FLAT test payloads never exercised).
sub_write(){ printf '{"session_id":"s1","hook_event_name":"PreToolUse","agent_id":"%s","agent_type":"%s","tool_name":"Write","tool_input":{"file_path":"%s","content":"hi"}}' "$1" "$2" "$3"; }
sub_read(){ printf '{"session_id":"s1","hook_event_name":"PreToolUse","agent_id":"%s","agent_type":"%s","tool_name":"Read","tool_input":{"file_path":"%s"}}' "$1" "$2" "$3"; }
main_read(){ printf '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Read","tool_input":{"file_path":"%s"}}' "$1"; }
sub_bash(){ printf '{"session_id":"s1","hook_event_name":"PreToolUse","agent_id":"%s","agent_type":"%s","tool_name":"Bash","tool_input":{"command":"%s"}}' "$1" "$2" "$3"; }

RT="production-framework:researcher"

# ---------------------------------------------------------------------------
# G1 — FRICTION-54 W1+W3 end-to-end (the 15:46:42Z/15:48:43Z live shape):
# dispatch declares "scope_write: docs/research/out.md — write nothing else."
# (line-anchored, prose-tailed); the agent then Writes its declared file with
# an ABSOLUTE doubled-separator path. Must be ALLOWED.
# ---------------------------------------------------------------------------
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"You are the researcher.\\nscope_write: docs/research/out.md — write nothing else.\\nGo.\"}" >/dev/null
OUT=$(run_pre "$(sub_write r-A "$RT" "${TMP}//docs//research//out.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "G1 FRICTION-54: sub-agent Write of its OWN declared output (absolute path, prose-tailed scope) must NOT deny" "$OUT";;
  *) pass "G1 FRICTION-54: absolute-path write of own declared output ALLOWED";;
esac
teardown

# ---------------------------------------------------------------------------
# G1b — FRICTION-54 W3 bracket grammar: "scope: code. scope_write:" mid-line,
# bracketed list on the NEXT line, prose after the bracket. The parser must
# terminate at "]" and record the clean path (the 2.8.0 parser records "").
# ---------------------------------------------------------------------------
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"EXECUTE per plan.\\nscope: code. scope_write:\\n[docs/research/out2.md] — write nothing else.\\nGo.\"}" >/dev/null
GOT_SW=$(grep -o '"scope_write":"[^"]*"' "$AA" 2>/dev/null | head -1 | sed 's/^"scope_write":"//; s/"$//')
if [ "$GOT_SW" = "docs/research/out2.md" ]; then
  pass "G1b bracket parse: scope_write recorded clean, terminated at ]"
else
  bad "G1b bracket parse: want [docs/research/out2.md] got [$GOT_SW]" "$GOT_SW"
fi
OUT=$(run_pre "$(sub_write r-B "$RT" "${TMP}/docs/research/out2.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "G1b: in-scope write against bracket-declared scope must NOT deny" "$OUT";;
  *) pass "G1b: in-scope write against bracket-declared scope ALLOWED";;
esac
teardown

# ---------------------------------------------------------------------------
# G2 — FRICTION-53: sub-agent Reads must NOT increment the main-session
# counter and must NEVER be denied by heavy-read-dispatch (the gate's remedy
# is the researcher — it cannot be denied by the prescribing gate).
# ---------------------------------------------------------------------------
setup
session_json "true"
O4=""
for i in 1 2 3 4; do O4=$(run_pre "$(sub_read r-C "$RT" "${TMP}/src/a.ts")"); done
CNT=$(read_counter)
case "$O4" in
  *'heavy-read-dispatch'*) bad "G2 FRICTION-53: 4th sub-agent Read must NOT be denied" "$O4";;
  *) pass "G2 FRICTION-53: sub-agent Reads never denied by heavy-read floor";;
esac
if [ "${CNT:-0}" = "0" ]; then
  pass "G2b counter: sub-agent Reads left main-session counter at 0"
else
  bad "G2b counter: sub-agent Reads incremented main counter to ${CNT}" "$CNT"
fi
teardown

# G2c control — 4 MAIN-session in-tree Reads (nested tool_input): 4th DENIED.
setup
session_json "true"
O4=""
for i in 1 2 3 4; do O4=$(run_pre "$(main_read "${TMP}/src/a.ts")"); done
case "$O4" in
  *'heavy-read-dispatch'*) pass "G2c control: 4th main-session in-tree Read still DENIED (floor lives)";;
  *) bad "G2c control: 4th main-session Read SHOULD deny" "$O4";;
esac
teardown

# ---------------------------------------------------------------------------
# G3 — FRICTION-52: OUT-OF-TREE main-session Reads (harness memory, user-level
# skill assets) never increment and are never denied.
# ---------------------------------------------------------------------------
setup
session_json "true"
OUTSIDE=$(mktemp -d)
mkdir -p "$OUTSIDE/.claude/skills"
O4=""
for i in 1 2 3 4; do O4=$(run_pre "$(main_read "${OUTSIDE}/.claude/skills/ref.md")"); done
CNT=$(read_counter)
case "$O4" in
  *'heavy-read-dispatch'*) bad "G3 FRICTION-52: out-of-tree Read must NOT be denied" "$O4";;
  *) pass "G3 FRICTION-52: out-of-tree Reads never denied";;
esac
if [ "${CNT:-0}" = "0" ]; then
  pass "G3b counter: out-of-tree Reads left the counter at 0"
else
  bad "G3b counter: out-of-tree Reads incremented counter to ${CNT}" "$CNT"
fi
rm -rf "$OUTSIDE"
teardown

# ---------------------------------------------------------------------------
# G4 — FRICTION-55 T1: interrogative-lead prompt ending "?" is question-shaped
# even with build verbs ("Can I use ... to build ...?"). Drives the REAL
# user-prompt-submit classifier.
# ---------------------------------------------------------------------------
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"Can I use the ICM skill to build myself an AI video editor?"}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "false" ]; then
  pass "G4 FRICTION-55: interrogative + build verb + ? -> question-shaped"
else
  bad "G4 FRICTION-55: 'Can I ... build ...?' classified task-shaped (${TS})" "$TS"
fi
teardown

# G4b control — imperative build prompt still task-shaped.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"Please build the ICM exporter."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "G4b control: imperative build prompt still task-shaped"; else bad "G4b control: should be task-shaped, got ${TS}" "$TS"; fi
teardown

# G4c — interrogative + debug verbs + "?" -> question-shaped.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"How do I fix the login bug?"}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "false" ]; then pass "G4c: 'How do I fix ...?' -> question-shaped"; else bad "G4c: interrogative debug question classified task-shaped (${TS})" "$TS"; fi
teardown

# G4d guard — interrogative LEAD without trailing "?" stays task-shaped
# (the exemption must not swallow polite imperatives).
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"Can you build the exporter please."}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "G4d guard: 'Can you build ... please.' (no ?) stays task-shaped"; else bad "G4d guard: over-exemption — got ${TS}" "$TS"; fi
teardown

# ---------------------------------------------------------------------------
# G5 — FRICTION-55 T2: the tier arm is MAIN-session state. A sub-agent's
# mutating Bash never evaluates against it (15:49:06Z live deny).
# ---------------------------------------------------------------------------
setup
session_json "true"
OUT=$(run_pre "$(sub_bash r-D "$RT" "git push origin main")")
case "$OUT" in
  *'tier-selection'*) bad "G5 FRICTION-55: armed tier gate must NOT deny a sub-agent Bash" "$OUT";;
  *) pass "G5 FRICTION-55: sub-agent Bash exempt from the main-session tier arm";;
esac
teardown

# G5b control — main-session mutating Bash under the same arm still DENIED.
setup
session_json "true"
OUT=$(run_pre '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git push origin main"}}')
case "$OUT" in
  *'tier-selection'*) pass "G5b control: main-session mutating Bash still DENIED";;
  *) bad "G5b control: SHOULD deny" "$OUT";;
esac
teardown

# ---------------------------------------------------------------------------
# G6 — FRICTION-54 W2: two same-type concurrent agents; the check must bind
# each agent to ONE record (first-write claim), never the pooled union.
# ---------------------------------------------------------------------------
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research A.\\nscope_write: docs/aaa.md\\nGo.\"}" >/dev/null
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research B.\\nscope_write: docs/bbb.md\\nGo.\"}" >/dev/null
# s1: rA writes its own file -> allowed (self-selects + claims record A)
OUT=$(run_pre "$(sub_write r-A "$RT" "${TMP}/docs/aaa.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "G6-s1: rA in-scope write must be allowed" "$OUT";;
  *) pass "G6-s1: rA self-selected its own record (in-scope write allowed)";;
esac
# s2: rA now writes the SIBLING's file -> must DENY (the union would allow
# it), and the deny must attribute the agent's OWN bound record (QA LOW-D2 —
# coverage for the "(this agent's bound record)" attribution the deny carries).
OUT=$(run_pre "$(sub_write r-A "$RT" "${TMP}/docs/bbb.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*)
    case "$OUT" in
      *'docs/aaa.md'*"bound record"*) pass "G6-s2 W2: cross-agent write DENIED, bound record attributed (LOW-D2)";;
      *) bad "G6-s2 LOW-D2: deny lacks bound-record attribution (want docs/aaa.md + 'bound record')" "$OUT";;
    esac;;
  *) bad "G6-s2 W2: rA writing rB's file must DENY — pooled-union leak" "$OUT";;
esac
# s3: rB out-of-everything write -> DENY with candidate attribution. QA H2
# ruling (2026-08-17) revised the semantics: an UNBOUND agent is evaluated
# against the full un-stopped candidate set (identity keying binds agents,
# it does not exclusively consume records), so the deny may honestly list
# every candidate — it must at minimum name rB's real record (bbb.md).
OUT=$(run_pre "$(sub_write r-B "$RT" "${TMP}/docs/ccc.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*)
    case "$OUT" in
      *'bbb.md'*) pass "G6-s3 W2: out-of-scope write denied with candidate attribution";;
      *) bad "G6-s3 W2: deny message missing this agent's candidate record (bbb.md)" "$OUT";;
    esac;;
  *) bad "G6-s3: out-of-scope write SHOULD deny" "$OUT";;
esac
teardown

# G6c — no agent_id, >1 same-type candidate. QA H2 ruling revised the
# semantics: an identity-less agent cannot be bound, so every write is
# evaluated against the full candidate union — out-of-scope must DENY
# (enforcement never silently disables), in-scope must allow.
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research A.\\nscope_write: docs/aaa.md\\nGo.\"}" >/dev/null
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research B.\\nscope_write: docs/bbb.md\\nGo.\"}" >/dev/null
OUT=$(run_pre "{\"session_id\":\"s1\",\"hook_event_name\":\"PreToolUse\",\"agent_type\":\"${RT}\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"${TMP}/docs/zzz.md\",\"content\":\"hi\"}}")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) pass "G6c: identity-less out-of-scope write DENIED against the candidate union";;
  *) bad "G6c: identity-less out-of-scope write must DENY (silent no-enforcement)" "$OUT";;
esac
OUT=$(run_pre "{\"session_id\":\"s1\",\"hook_event_name\":\"PreToolUse\",\"agent_type\":\"${RT}\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"${TMP}/docs/aaa.md\",\"content\":\"hi\"}}")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "G6c-b: identity-less IN-scope write must be allowed" "$OUT";;
  *) pass "G6c-b: identity-less in-scope write allowed";;
esac
teardown

# ===========================================================================
# QA follow-up block (qa-v290-report.md, 2026-08-17) — H1/H2/M1/M2/M5/L3.
# Each Q-test encodes the ruling's post-fix invariant; the RED baseline at
# 9534f01 is quoted in the implementation report.
# ===========================================================================

# Q1 — H1: Windows (drive-lettered) paths compare case-insensitively across
# the WHOLE path, not just the drive letter.
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Report agent.\\nscope_write: C:/Users/Atyab/Proj/docs/rep.md\\nGo.\"}" >/dev/null
OUT=$(run_pre "$(sub_write r-H1 "$RT" "c:/users/atyab/proj/docs/rep.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "Q1 H1: case-variant spelling of the SAME Windows file must NOT deny" "$OUT";;
  *) pass "Q1 H1: drive-lettered paths match case-insensitively (full path)";;
esac
teardown

# Q1b — H1 guard: POSIX paths keep case-sensitivity.
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Report agent.\\nscope_write: ${TMP}/CaseDir/rep.md\\nGo.\"}" >/dev/null
OUT=$(run_pre "$(sub_write r-H1b "$RT" "${TMP}/casedir/rep.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) pass "Q1b H1 guard: POSIX case difference still denies (case-sensitive)";;
  *) bad "Q1b H1 guard: POSIX paths must stay case-sensitive" "$OUT";;
esac
teardown

# Q2 — H2 theft ordering: r-X's first write hits the SIBLING's declared file.
# The innocent sibling must still land its own file afterwards (no cross-bind
# deadlock), and r-X is locked to whatever it bound — its later write to the
# OTHER record's file is denied (lifetime consistency).
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research A.\\nscope_write: docs/aaa.md\\nGo.\"}" >/dev/null
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research B.\\nscope_write: docs/bbb.md\\nGo.\"}" >/dev/null
run_pre "$(sub_write r-X "$RT" "${TMP}/docs/bbb.md")" >/dev/null   # undecidable first write (residual: allowed, binds r-X)
OUT=$(run_pre "$(sub_write r-Y "$RT" "${TMP}/docs/bbb.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "Q2 H2: innocent sibling deadlocked — its OWN declared file denied after a sibling's stray first write" "$OUT";;
  *) pass "Q2 H2: innocent sibling still lands its own declared file";;
esac
OUT=$(run_pre "$(sub_write r-X "$RT" "${TMP}/docs/aaa.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) pass "Q2b H2: bound agent held to ONE record for its lifetime (cross-record write denied)";;
  *) bad "Q2b H2: agent escaped its binding" "$OUT";;
esac
teardown

# Q3 — H2 exhaustion: a bound record must NOT vanish from enforcement — a
# later same-type agent writing out-of-scope is denied, never silently freed.
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Report agent.\\nscope_write: docs/rep.md\\nGo.\"}" >/dev/null
run_pre "$(sub_write r-Q "$RT" "${TMP}/docs/rep.md")" >/dev/null    # binds the only record
OUT=$(run_pre "$(sub_write r-Q2 "$RT" "${TMP}/docs/other.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) pass "Q3 H2: exhausted candidate pool still enforces (out-of-scope write denied)";;
  *) bad "Q3 H2: all-records-bound disabled enforcement (silent allow)" "$OUT";;
esac
teardown

# Q4 — M1 ghost claim: a stale/foreign-format claim row (positional ordinal,
# no content key) must never push an agent onto the wrong record.
setup
NOW_E=$(date +%s)
printf '{"started_at":"x","started_at_epoch":%d,"subagent_type":"%s","scope_write":"docs/qqq.md","scope_read":"","event":"start"}\n' "$NOW_E" "$RT" >> "$AA"
printf '{"started_at":"x","started_at_epoch":%d,"subagent_type":"%s","scope_write":"docs/ppp.md","scope_read":"","event":"start"}\n' "$NOW_E" "$RT" >> "$AA"
printf '{"timestamp":"x","event":"claim","agent_id":"r-P","subagent_type":"%s","ordinal":1}\n' "$RT" >> "$AA"
OUT=$(run_pre "$(sub_write r-P "$RT" "${TMP}/docs/ppp.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) bad "Q4 M1: ghost/ordinal claim denied a fresh agent its own record" "$OUT";;
  *) pass "Q4 M1: ghost claim ignored — fresh agent lands via content-keyed evaluation";;
esac
teardown

# Q5 — M1 GC-ability: bind rows must carry started_at_epoch so the 4h GC in
# subagent-stop reclaims them together with the record they reference.
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Report agent.\\nscope_write: docs/rep.md\\nGo.\"}" >/dev/null
run_pre "$(sub_write r-G "$RT" "${TMP}/docs/rep.md")" >/dev/null
CLAIM_LINE=$(grep '"event":"claim"' "$AA" 2>/dev/null | tail -1)
case "$CLAIM_LINE" in
  *'started_at_epoch'*) pass "Q5 M1: bind row carries started_at_epoch (GC-coherent with its record)";;
  *) bad "Q5 M1: bind row not GC-able (no epoch field)" "$CLAIM_LINE";;
esac
teardown

# Q6 — M2 precedence: migration/destructive intent OUTRANKS the interrogative
# exemption — compound question-phrased mutation prompts stay task-armed.
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"What is the tenancy model, and then migrate the users table and drop the legacy column and push to prod?"}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "Q6 M2: interrogative + migrate/push-to-prod stays task-armed"; else bad "Q6 M2: compound migration question disarmed the gate (${TS})" "$TS"; fi
teardown
setup
run_ups '{"session_id":"s1","hook_event_name":"UserPromptSubmit","prompt":"How should we do this - go ahead and delete the staging database and rebuild the schema?"}' >/dev/null
TS=$(task_shape)
if [ "$TS" = "true" ]; then pass "Q6b M2: interrogative + delete-database stays task-armed"; else bad "Q6b M2: destructive question disarmed the gate (${TS})" "$TS"; fi
teardown

# Q7 — M5: dot-segment traversal cannot escape a declared scope.
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"Research agent.\\nscope_write: docs/research\\nGo.\"}" >/dev/null
OUT=$(run_pre "$(sub_write r-T "$RT" "${TMP}/docs/research/../../secrets/leak.md")")
case "$OUT" in
  *'subagent-scope-write-enforcement'*) pass "Q7 M5: ../ traversal out of the declared scope DENIED";;
  *) bad "Q7 M5: traversal escaped the scope prefix" "$OUT";;
esac
teardown

# Q8 — L3: multi-line bracket lists record clean comma-separated scope
# strings (no doubled commas).
setup
run_pre "{\"tool_name\":\"Agent\",\"subagent_type\":\"${RT}\",\"prompt\":\"EXECUTE.\\nscope_write:\\n[docs/a9.md,\\n docs/b9.md]\\nGo.\"}" >/dev/null
GOT_SW=$(grep -o '"scope_write":"[^"]*"' "$AA" 2>/dev/null | head -1 | sed 's/^"scope_write":"//; s/"$//')
case "$GOT_SW" in
  *',,'*) bad "Q8 L3: doubled comma in recorded scope [$GOT_SW]" "$GOT_SW";;
  *'docs/a9.md'*) pass "Q8 L3: multi-line bracket list recorded clean";;
  *) bad "Q8 L3: bracket list not recorded [$GOT_SW]" "$GOT_SW";;
esac
teardown

# ---------------------------------------------------------------------------
# Q9 — QA delta blocker: the armed-intent stems must actually MATCH. The
# 2435b0d regex wrote '\b(migrat|deploy|...)\b'; a trailing \b after the stem
# 'migrat' can never sit before the e/i/o that always follows, so every
# migration-phrased interrogative still disarmed the gate. Four QA repros —
# each MUST classify task_shape=true (armed).
# ---------------------------------------------------------------------------
for P in \
  "Can you go ahead and migrate the schema?" \
  "Should we run the migration on the users table now?" \
  "Can you migrate the production database before the demo?" \
  "How do we migrate tenants between orgs?"; do
  setup
  run_ups "{\"session_id\":\"s1\",\"hook_event_name\":\"UserPromptSubmit\",\"prompt\":\"${P}\"}" >/dev/null
  TS=$(task_shape)
  if [ "$TS" = "true" ]; then
    pass "Q9 M2-delta: armed — ${P}"
  else
    bad "Q9 M2-delta: interrogative exemption still disarms migration intent (${TS}) — ${P}" "$TS"
  fi
  teardown
done

# ---------------------------------------------------------------------------
# Q10 — QA NOTE-D2-1: the same stem+\b defect class in the CARD regexes.
# 'build\b' never matches 'building', 'deploy\b' never matches 'deploying',
# 'fix\b'/'crash\b'/'error\b'/'regress\b' miss their inflections — imperative
# work statements classified task_shape=false. Each MUST classify true.
# ---------------------------------------------------------------------------
for P in \
  "Start building the exporter now." \
  "Go ahead and start deploying to prod." \
  "Start fixing the login regression now." \
  "The import keeps crashing and throwing errors."; do
  setup
  run_ups "{\"session_id\":\"s1\",\"hook_event_name\":\"UserPromptSubmit\",\"prompt\":\"${P}\"}" >/dev/null
  TS=$(task_shape)
  if [ "$TS" = "true" ]; then
    pass "Q10 D2-1: armed — ${P}"
  else
    bad "Q10 D2-1: boundary-dead card stem left this disarmed (${TS}) — ${P}" "$TS"
  fi
  teardown
done

[ "$fail" -eq 0 ] && echo "--- ALL GREEN ---" || echo "--- RED ---"
exit $fail
