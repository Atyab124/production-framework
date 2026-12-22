# Production Framework v2 — Release Notes

## v2.9.1 (2026-08-17) — Bypass-scanner positional match + slash-command classification

**Theme:** two gate-integrity bugs found the same day v2.9.0 merged, both caught by live telemetry and closed red-test-first (`tests/hooks/bypass-scanner.test.sh`, 17 assertions, CI-wired).

- **B1 — inline bypass token was a substring match** (`pre-tool-use`): documentation that merely MENTIONED the grammar logged phantom bypasses and slipped the armed tier gate, polluting the bypass-rate telemetry `configure-project-gates` scores on. The token is now honored only in variable-assignment position at command start (other leading assignments may precede it); the deny message teaches the positional form.
- **B1 second route — read-only fast path matched leading `cat` with an output redirect**: `cat >> file << EOF` is a write; the only fast-path-legal redirect forms are `2>/dev/null` and `2>&1` (discard/merge — no file touched); `2>file` and `2>>file` write a file and disqualify like any other `>` (semantics corrected by QA round-2 H-3). Known residuals (disclosed): a read-verb command CHAINED into a mutation (`cat f && git commit`) still rides the fast path — QA round 2 confirmed it allows without logging; and the redirect check operates on the extracted command string, which a pre-existing escaped-quote truncation bounds (QA H-1, F-M365 class) — extraction fix queued with its own red tests across every COMMAND consumer.
- **W1/W2 — slash-command prompts classified by the invoked skill BODY** (`user-prompt-submit`): /explain's own body text ("failing", "broken") armed the tier gate on a pure explanation turn (live, 2026-08-17). Command-wrapper prompts now classify by their `<command-args>` alone: bare invocations never arm; interrogative-lead args are questions without needing a trailing "?"; armed-intent and card matching still run against args, so "/ask migrate the users table" stays armed.

## v2.9.0 (2026-08-17) — Gate actor-scoping retune: session-global state stops billing per-agent actors

**Theme:** the 2026-08-16 session produced 9+ live denies from three gates and **every one was a misfire** — one root class wearing three hats: *session-global hook state applied to per-agent actors* (FRICTION-53 read counter, FRICTION-54 pooled write scopes, FRICTION-55 tier arming). All three retunes were ratified in `docs/plans/2026-08-16-gates-rerun-delta.md` (§1.3, §1.4, §1.6; fix order U-11 → U-05 → tier per §4.3). Zero gate-state movement: no activations, no deactivations — predicate repairs only.

### U-11 `subagent-scope-write-enforcement` (FRICTION-54 W1/W2/W3)
- **W1 canonicalization:** `path_matches_scope` gains a canonical-absolute branch — both sides resolved against `PROJECT_DIR` (`canonicalize_path`: backslash→slash, doubled-separator collapse, drive-letter lowercase), compared at a segment boundary. The live Windows default shape (absolute `C://…//` target vs repo-relative declared scope) now matches. F-M365-6's suffix cases kept for foreign-root paths.
- **W2 per-agent selection (identity keying — revised by QA H2 pre-merge):** new `select_agent_scope_record` keys scope enforcement by the envelope-anchored `agent_id`/`agent_type` (FRICTION-45 anchor). An unbound agent is evaluated against every un-stopped record of its type; an allow-side match **binds** the `agent_id` to that record for its lifetime (content-keyed by type + scope + record epoch, GC-coherent with the record it references). Bindings constrain the bound agent only — records are never consumed, so a stray write can neither deadlock an innocent sibling nor exhaust the pool into silent no-enforcement; a deny never binds; identity-less agents get union enforcement on every write. Residual (F-M365-4): an agent whose FIRST write lands inside a sibling's declared scope is indistinguishable without a harness dispatch id — it binds there and is held to that record from then on.
- **W3 bracket grammar:** `parse_scope_path_list` parses `scope_write:`/`scope_read:` as a bracketed path list terminating at `]`, never end-of-line — dispatch-prompt prose ("— write nothing else.") can no longer leak into the parsed scope. Mid-line labels (`scope: code. scope_write:`) honored only when a bracket follows; legacy single-line declarations keep working with prose tails stripped.

### U-05 `heavy-read-dispatch` (FRICTION-52/53)
- **Actor scope:** the catalog row always said `"AND main_session (not sub-agent)"` — the hook now implements it. Sub-agent Reads (envelope `agent_type`) never touch the counter and are never denied: the gate's own N=4 citations all constrain the orchestrator, none the worker — the worker reading many files IS the pattern, and the prescribed remedy (a researcher) must never be denied by the prescribing gate.
- **Path scope:** the counter bills only paths under `PROJECT_DIR` — harness memory and user-level skill assets under `~/.claude` are session infrastructure, not deliverable source.
- **NOT changed:** the 3-vs-4 threshold disagreement (catalog `>=3` vs hook `-ge 4`) is held for the §4.1 user ruling; the hook stays at `-ge 4` and `docs/catalog/` was outside this change's scope.

### `tier-selection-on-task-shape` (FRICTION-55 T1/T2)
- **T1 classifier:** interrogative-lead exemption — a prompt opening with can/should/how/what/why/is/do(es) and ending `?` classifies question-shaped even with build/debug verbs present ("Can I use the ICM skill to *build* myself an AI video editor?" armed the gate live). No trailing `?` → no exemption, so polite imperatives stay task-shaped.
- **T2 arm binding:** the tier arm is main-session state — sub-agent tool events (envelope-anchored identity) never evaluate against it. Sub-agent writes remain bound by U-11; sub-agent Bash remains bound by destructive-ops/dep-add.

### Housekeeping + lint
- Three stale "42" catalog totals in `configure-project-gates/SKILL.md` (frontmatter, Phase-2 size note — actual 1353 lines / 47 entries, Citations) → 47 (drift register H2/H3).
- One consistent STACK-PATTERNS story in the two files change 6 was scoped to — `configure-project-gates/SKILL.md` (:28/:92/:101) and root `CLAUDE.md` (:65, :238): the ghost path `templates/STACK-PATTERNS.md` (exists nowhere) replaced with canonical instance `docs/STACK-PATTERNS.md` + `CONFIG.yaml > trigger_path_overrides:` + `templates/STACK-PATTERNS.template.md` fallback (map C9 Known-drift). **Eight further call sites still carry the ghost path** (agents/builder.md:100, database-engineer.md:32, qa.md:118; skills/audit-trail:129, gate-3-production-check:96, slo-sli-contracts:152, tenant-isolation:111; templates/STACK-PATTERNS.template.md:199 — QA M4) — queued as a follow-up, not silently claimed done.
- `structural-check.sh` gains the catalog-TOTALS cross-check FRICTION-43 promised but never shipped: `hard-gates.json` id count == `hard-gates.md` gate-heading count == every explicit total claim on the three normative surfaces (the skill, `hard-gates.md`'s own "Catalog total: N rows" line, `docs/notebook-lm-context.md` — widened per QA M3). Verified failing on doctored 42-claim and 46-heading fixtures AND on the real pre-fix tree (hard-gates.md + notebook-lm 42s), passing after.

### QA hardening pass (same release — branch was unreleased, no 2.9.1 split)

Adversarial QA (2 HIGH, 5 MEDIUM, 3 LOW; verdict APPROVE_WITH_FIXES) probed beyond the suite and every HIGH/MEDIUM was folded in pre-merge — credit to the QA dispatch's synthetic-envelope probes:
- **H1:** `canonicalize_path` case-folded only the drive letter — a one-character case difference between the declared scope and the emitted path re-created FRICTION-54's deny on Windows. Drive-lettered paths now case-fold in full; POSIX paths stay case-sensitive.
- **H2:** the first-write claim design let one agent bind a sibling's record and deadlock both, and an exhausted candidate pool silently disabled enforcement. Replaced with identity keying (above).
- **M1:** bind rows are epoch-stamped + content-keyed so the 4h GC reclaims them with their records; ghost/ordinal claims are ignored and can never deny a fresh agent.
- **M2:** migration/destructive/deploy intent now outranks the interrogative exemption — compound question-phrased mutation prompts ("What is the tenancy model, and then migrate … and push to prod?") stay task-armed.
- **M3/L1/L2:** lint claim-scan widened; stale 42-totals fixed in `hard-gates.md:1332` + five `notebook-lm-context.md` claims; `gate-actor-scoping.test.sh` wired into CI.
- **M5:** dot-segment traversal (`scope/../../x`) can no longer escape a scope-prefix compare (pre-existing at 2.8.0, closed here). **L3:** multi-line bracket lists record without doubled commas.

**Tests:** `tests/hooks/gate-actor-scoping.test.sh` — 30 assertions driving the REAL hooks with realistic envelopes (nested `tool_input`, envelope `agent_id`/`agent_type`, absolute doubled-separator + case-variant + dot-traversal targets, prose-tailed + bracketed scope lists). 12 were RED on the 2.8.0 hooks and 10 more RED at the pre-QA branch tip — the prior flat-payload suites stayed GREEN through every live misfire (FRICTION-54 addendum #2's test-vs-shipped-path drift class, now closed). Full suite: 57/57 GREEN (3+5+11+8+30).

**Honest caveats:**
- **Fixes take effect on plugin reinstall** — live sessions run the installed plugin cache, so a session started on 2.8.0 keeps the misfiring predicates until reinstall + restart. The 2026-08-17 retune Builder itself ran under the 2.8.0 cache with the documented shell-write/inline-bypass workarounds.
- Identity keying is the strongest binding the envelope contract offers; true dispatch-id correlation (F-M365-4) still needs harness support — the first-write-inside-a-sibling's-scope residual above is the remaining gap.
- Eight runtime agent/skill bodies still name the ghost `templates/STACK-PATTERNS.md` path (QA M4 list above) — follow-up, not in this release.
- `docs/notebook-lm-context.md` §9's tier breakdown still describes the v2.4-era floor (9 universal gates vs today's 12) — the totals are fixed, the enumeration is not; queued as doc-refresh follow-up.

**Citations (binding rule):** all retunes are predicate repairs of existing catalog gates whose enterprise grounding ships in their rows — U-05: Anthropic *Effective Context Engineering* (isolated subagent context windows), LangGraph supervisor, AutoGen orchestrator+worker, CrewAI manager+worker (N=4, all arguing FOR the worker exemption); U-11: LangGraph runtime-enforced parallel-write scope (R3 binding); FRICTION-45/F-M365-6 in-repo precedents. Evidence: `.framework-state/decision-log.jsonl` 2026-08-16T15:36–15:51Z; FEEDBACK FRICTION-52/53/54(+2)/55(+1).

---

## v2.8.0 (2026-07-03) — feedback-loop-escalation (U-12): the flywheel's last manual link, closed

**Theme:** v2.7.0 made feedback *capture* (decision-log.jsonl) and *consumption* (configure-project-gates re-runs, active-gates-fresh staleness checks) mechanical — but *writing* FEEDBACK entries remained a judgment call behind the stop digest's "log durable friction" nudge. That is precisely the unprompted-question gap the framework exists to close, and it starves the retuning loop on long autonomous runs (the Acme deployment scenario).

**New universal-floor gate `feedback-loop-escalation` (U-12), hooks/stop:**
- Pressure window = gate events since `docs/FEEDBACK.md` was last modified (mtime-keyed, persisted in `.framework-state/feedback-pressure.json`).
- ≥3 bypasses OR ≥10 denies accumulated with zero new FEEDBACK entries → the Stop is **blocked once** with a triage instruction: per recurring gate, append a durable friction entry or a one-line dismissal.
- Any write to FEEDBACK.md resets the window. `stop_hook_active: true` suppresses re-blocking (Anthropic loop-safety contract, verified 2026-07-03). Kill switch honored. Non-Claude harnesses get advisory `additionalContext` only.
- The escalation logs itself to decision-log and advances the digest cursor past its own line — the gate's telemetry never feeds its own pressure.

**Counts:** universal floor 11 → 12; catalog 46 → 47. Parity enforced by the (updated) structural cross-reference lint.

**Tests:** `tests/hooks/feedback-loop-escalation.test.sh` — 8 assertions (threshold, once-per-window, FEEDBACK-write reset, stop_hook_active suppression, kill switch, cross-turn accumulation, deny-threshold). Wired into CI.

**Citations (binding rule):** Anthropic Claude Code hooks reference — Stop `decision: block` + `stop_hook_active` (code.claude.com/docs/en/hooks, verified 2026-07-03); in-repo precedent `active-gates-fresh` (FEEDBACK-mtime keying) + U-10 (stop-time block); Google SRE Workbook Error Budget Policy / DORA closed feedback loops; FEEDBACK NOTE-49.

**Caveat:** same live-verification debt as v2.7.0 — blocked-Stop behavior confirmed by black-box hook tests; needs one real over-threshold session post-reinstall.

---

## v2.7.0 (2026-07-03) — Question-shaped gates + mechanical-floor repair (NORTH STAR release)

**Theme:** the framework's design target is *question-injection at decision points, not gate-multiplication* (NORTH STAR, FEEDBACK 2026-07-03). This release (a) repairs the mechanical floor — a whole-repo audit found three load-bearing gates that never actually fired — and (b) ships the question-injection architecture: task-shape detection + ≤10-line question cards at UserPromptSubmit, question cards at the top of decision skills, and a Stop-hook gate-telemetry digest. Driven by a full read of docs/FEEDBACK.md (§1–§23, FP-1–FP-21, FRICTION-38–NOTE-50).

### Mechanical-floor fixes (each was a silent no-op or active harm)

| Fix | Was | Evidence |
|---|---|---|
| PreToolUse matcher now includes `Read\|Task\|mcp__.*` | `heavy-read-dispatch` (universal floor) was UNREACHABLE dead code; Gate A's MCP `apply_migration` branch never fired; Task-dispatching harnesses bypassed all dispatch gates | FRICTION-38/40; regression test T5 |
| U-10 `agent-output-file-landed` correlates on the stop event's `agent_type` (fallback subagent_type; windowed any-type last resort) + resolves declared paths against PROJECT_DIR | The verifier keyed on stop-side `subagent_type`, which is `"unknown"` in real payloads (own evidence §14.1 / F-V41) — the flagship v2.6.0 gate silently no-opped on every real dispatch | FRICTION-39; tests T1/T2 |
| `path_matches_scope()` — glob-aware, doubled-slash-normalized, segment-boundary matching for BOTH the write-side scope check and the read-side intersection check | `grep -qF` substring matching denied every in-scope sub-agent write with a glob scope (`src/app/**`) or Windows path; forced universal PF_BYPASS | F-M365-6; tests T3/T3b/T4 |
| Tier gate arms ONLY on task-shaped human prompts; read-only Bash exemption broadened (incl. `git remote`/`rev-parse`/bare `ls`); inline `PF_BYPASS=tier-selection` in the command string honored; deny message is question-shaped | Gate re-fired on questions, continuations, notifications, `git status` — F-V9's 10x-refire + §4 bypass-fatigue + F-M365-2 | tests T6/T6b/T7 |
| SubagentStop reconciliation: fires once per wave; `wave-<id>*.md` glob presence check (matches the skill's mandated `-<UTC>` suffix); requires ≥2 dispatches in-window; 4-hour event GC | Reminder re-fired indefinitely on resolved waves (10 consecutive identical fires); single-agent research sessions tripped a parallel-returns gate | F-RECON-LOOP + FP-20 + §14.1; tests T8/T9 |
| warn-counts.json reset per session; `agent_type` parsed only from the hook envelope (before `tool_input`) | warn gates silently hardened to block over a gate's lifetime; a Write whose CONTENT contained "agent_type" was misclassified as a sub-agent write | FRICTION-44/45 |
| `.framework-state/active-gates.yaml` is COMMITTED (gitignore negation); meta-project yaml regenerated | The per-project gate contract was machine-ephemeral — every fresh clone silently ran floor-only; this very repo had 18 "active" gates and zero enforced | FRICTION-41 |

### NORTH STAR architecture (new)

- **`hooks/user-prompt-submit`** — classifies each human prompt (build/debug/migration shape), stores `last_prompt_task_shape` (the tier gate's arming predicate), resets the heavy-read counter per deliverable, and **injects a ≤10-line question card** as additionalContext on task-shaped prompts. Cards ask the questions FEEDBACK proves Opus doesn't ask unprompted (does this already exist? which boundaries does the critical path cross? is any doc older than the newest migration? who verifies at the app layer?). Citation: in-repo SessionStart/SubagentStop additionalContext precedent; Anthropic "smallest set of high-signal tokens"; CC hooks UserPromptSubmit contract.
- **`hooks/stop` (NEW)** — delta digest of gate activity (denied/warned/bypassed + top gates) injected only on turns where gates fired; closes the write-only-telemetry loop (NOTE-49). Side-effect contract: touches nothing outside `.framework-state/` (FP-21).
- **Question cards** at the top of decision skills (cto-mode, cycle-selection, tier-selection, claude-md-design) + the convention codified in writing-skills. The card IS the skill's injectable payload; bodies are reference.

### New skill + cycle shapes

- **`skills/claude-md-design`** (FEEDBACK §1.1/§1.4 — highest-leverage queued item): length bounds (200/300/400), three-bucket placement, Section-J table format, Quick-Links, end-loading (MMMT-IF), trim-and-measure with mechanical signals (violation grep + line-count drift; the author-annotation approach is dropped per §1.4's honest verification).
- **Constrained-Host Phase 0 + walking-skeleton** build-cycle variant (R71 — Outlook add-in whack-a-mole doctrine) in cycle-selection.
- **Closure-pipeline shape** (FP-4/FP-8/FP-9): tracker-doc state machine + Closer/Validator/Tester workers + pick→parallel-isolated(CURRENT-HEAD)→sequential-merge trio in cycle-selection + dispatching-parallel-agents.
- **cto-mode**: dispatch boundary-coverage check (§17 N6/N7), fork-architecture parallel-fix check (§18 N9), batch manifest (NOTE-23d), CTO judgment seats (EVOLUTION-24), workflow-suggestion step (§19.4-16), FP-16 re-dispatch corollary.

### Agent-prompt amendments (receiving-side of FEEDBACK §3/§16/§20 + FP-15/16 + STRENGTH-23a/b)

Builder: scope-cut grammar (WITHIN LATITUDE / FROM SPEC — N3), reused-pattern preconditions (N2), brand-string re-authoring (N5), identifier grep-citation in docs (FP-15), live app-layer integration test for SECDEF/`auth.uid()` paths (§3.4). QA: end-to-end artifact AC (N1), app-layer entry-point invocation (Rule-51 refinement), class-fix sibling enumeration (FRICTION-34). Architect: evidence-coverage per UI surface (N6), full-body reuse reads (N7), SHIPPED-vs-APPLIED 3-state matrix (§3.2), substrate-before-surfaces + authority reconciliation + compiled design contract (FP-17), runtime_evidence column (§20.7). PM: §0 pre-spec existence audit (F-V34/FRICTION-29) + SHIPPED-vs-APPLIED. Debugger: live-invocation hard predicate — no failure-site assertion without a probe; provider-written rows are not proof; trace earliest-gate-forward (§3.3/FP-16). DBE: dry-apply before DONE (§8.1/STRENGTH-22a), substrate capability lookup (§8.2), clone-detection handover (§8.3), DEPENDENCY/ACTOR live-baseline discipline (§14.4). Security: crypto-contract-check (§20.4), validator symmetry (§20.3), audit-completeness-on-skip (§20.5). SRE: env byte-hygiene probe (STRENGTH-23b), platform plan-tier verification (FRICTION-23c).

### Drift catalog closed (FRICTION-43) + kept closed

Fixed: gate-3 "18"→19 dimensions; configure-project-gates floor 9→11 + catalog 42→46 counts + YAML example; session-start "13"→12 sub-agents; CLAUDE.md ghost `agents/cto.md`; builder.md ghost skills (`worktree-isolation`/`parsing-agent-returns`/`finishing-a-branch`); qa.md ghost `agent-return-parse` hook; cycle-selection ghost `backend-builder`; writing-plans path → `docs/plans/`; `templates/CONFIG.template.yaml` finally ships (F-V5). **Kept closed mechanically:** `scripts/structural-check.sh` gains `check_cross_references` (ghost-ref + count-parity + hooks.json-registration lint) and `.github/workflows/ci.yml` (NEW — first CI on this repo: hook syntax, hook regression tests, structural checks, version parity) runs on every push (FRICTION-42).

### Templates

STACK-PATTERNS gains: Platform Plan Limits (FRICTION-23c), framework-runtime trap rules (Next.js `"use server"` export shape FP-14; Tailwind v4 scanner traps FP-13; `NEXT_PUBLIC_*` inline race FP-19; generated-types alias preservation GOTCHA-22e), and the §20 UI↔runtime contract grep table (catalog parity, dead affordances, validator symmetry, picker→resolver trace, parallel-surface parity).

### Tests

`tests/hooks/v2-7-fixes.test.sh` — 11 new assertions (T1–T9 incl. controls); full suite 19/19 GREEN; all 7 hooks pass `bash -n`.

### Caveats (honest)

- Question-card content + skill-body changes have NOT been adversarially pressure-tested across sessions per the writing-skills eval discipline — evals owed before further tuning (same caveat class as prior releases).
- U-10's any-type last-resort correlation is a single-flight heuristic; true `agent_id` correlation remains the v2.8 target (F-M365-4).
- UserPromptSubmit additionalContext + Stop-hook injection verified script-level; live-session behavior needs one reinstall + restart to confirm (same verify-on-install protocol as v2.6.1).
- FEEDBACK items intentionally NOT shipped here (deferred with rationale): §20's new catalog gate rows (shipped as agent rules + STACK-PATTERNS greps instead — catalog machinery in v2.8), §19.4-13 hook-firing-on-Workflow-agents empirical verification (needs a live session), doc-claim-verifier as a hard gate (shipped as question-card line), brainstorming shortcuts (SP-tuned content; needs eval evidence), harness-level items (FP-6/7/10/12 Workflow-tool + permission-inheritance — not framework-repo territory; logged upstream).

---

## v2.6.1 (2026-06-01) — F-V41 fix (file-scope self-deadlock)

**Theme:** Bug-fix patch. The v2.5/v2.6 file-scope enforcement was both non-functional and actively harmful: a path-parse bug truncated every scope path at its first `n` (`production-framework/...` became `productio`), creating a garbage in-flight marker that (a) false-positive-blocked legitimate sequential handovers and (b) then blocked the main session from clearing it — a 30-minute self-deadlock. Surfaced via dogfood, logged as F-V41, fixed under the superpowers `systematic-debugging` discipline (root cause → failing test → fix → verify).

### Fixes
- **Defect 1 (parse truncation):** new `decode_json_string` + `parse_labeled_field` helpers in `hooks/pre-tool-use`; replaced all 5 truncating parses whose negated-newline character class was interpreted as "not backslash, not n", cutting every path at its first `n`. Scope/output_files now decode escaped newlines and parse line-oriented.
- **Defect 2 (no correlation):** new `compute_in_flight_writes` — in-flight = starts MINUS stops (FIFO per agent type, correlated on the stop event's `agent_type`); both read-side (`check_file_scope_intersection`) and write-side (`check_write_scope`) drop completed agents.
- **Defect 3 (main-session block):** `check_write_scope` now reads the call's `agent_type` from the hook input — main-session writes (no agent context) are no longer scope-restricted; a sub-agent's write is checked only against its own type's scope.

### Tests (new surface)
- `tests/hooks/scope-parsing.test.sh` (3 assertions) + `tests/hooks/correlation-and-scope.test.sh` (5, including controls proving the gates still deny correctly) — all green; both hooks pass `bash -n`.

### Files changed
| Path | Change |
|---|---|
| `hooks/pre-tool-use` | `decode_json_string` + `parse_labeled_field` + `compute_in_flight_writes`; 4 parse sites + read-side in-flight fixed |
| `hooks/v2-6-helpers.sh` | output_files parse via shared helper; `check_write_scope` writer-context + starts−stops correlation |
| `tests/hooks/*.test.sh` | NEW regression tests |
| `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | version 2.6.0 → 2.6.1 |
| `docs/PROJECT-PLAN.md` | F-V41 logged + marked FIXED-in-source |

**Caveats:** source-level fix — confirmed by unit/integration tests, **not yet live-verified** in an installed session (reinstall + restart to confirm). Defect 3 assumes a main-session Write's PreToolUse input carries no `agent_type` while a sub-agent's does (documented Claude Code contract; verify on re-enable). Citation-manifest row still owed per the CLAUDE.md binding rule.

---

## v2.6.0 (2026-05-27) — IN-DEVELOPMENT (mechanical-floor release)

**Theme:** "The framework can no longer trust sub-agent claims on output or migration baseline." Single-concept release closing the two most-recurring failure classes via hook-enforceable mechanics. PROMPT-only fixes deferred to v2.6.x / v2.7 per the mechanical-floor filter (FEEDBACK Appendix C).

**Plan persisted at:** docs/plans/v2-6-0-mechanical-floor.md.
**Research backing:** 4 of 6 parallel researcher dispatches (2026-05-27) directly relevant — consolidated at [docs/research/v2-6-design-research-2026-05-27.md](docs/research/v2-6-design-research-2026-05-27.md). All citations partially `[CITATION-DEGRADED]` — CTO direct re-verification on 2026-05-27 raised 6/10 highest-leverage URLs to verbatim status; one critical R1 mechanic correction caught (SubagentStop `decision: block` *prevents stopping*, not *re-prompts*).

### 5 new gates

| ID | Category | Surface | Severity |
|---|---|---|---|
| `agent-output-file-landed` (U-10) | universal floor | SubagentStop hook | critical / block (with re-extend up to 2 retries) |
| `subagent-scope-write-enforcement` (U-11) | universal floor | PreToolUse on `Write\|Edit` | standard / deny |
| SubagentStop event correlation (`agent_id` + `agent_type`) | infrastructure | SubagentStop hook | (no gate — schema expansion) |
| `mig-precondition-disclosure` Gate A (S-09) | stack-conditional (postgres + migrations) | PreToolUse on mig file/Bash/MCP apply | critical / block |
| `mig-dry-apply` Gate B (S-10) | stack-conditional (supabase_branching) | PostToolUse on mig write | critical / block (predicate-only in v2.6.0; full MCP apply deferred to v2.6.1) |

### Failure classes closed

- **§1 sub-agent reliability** — 4 narrative-only DONE recurrences + Architect file-isolation violation + SubagentStop event-correlation orphans (per FEEDBACK §1 + §14.1 + §14.2)
- **§2 migration precondition assumption** — 8 R57/F-22 recurrences in a single Acme cycle where DBE asserted baseline X exists; live DB / executor privilege / cross-mig dependency order said otherwise (FEEDBACK §14.4)

### Files changed

| Path | Change |
|---|---|
| `hooks/v2-6-helpers.sh` | NEW — 5 functions: `record_expected_outputs`, `check_write_scope`, `check_mig_precondition_disclosure`, `verify_expected_outputs_at_stop`, `run_mig_dry_apply` |
| `hooks/pre-tool-use` | Source helper + 3 call sites (Agent dispatch, Edit/Write, Bash) + per-project v2.6 kill switch |
| `hooks/subagent-stop` | Source helper + verify_expected_outputs_at_stop call + agent_id/agent_type capture (§1.3 correlation prep) |
| `hooks/post-tool-use` | NEW — sources helper + calls `run_mig_dry_apply` |
| `hooks/hooks.json` | Register PostToolUse on `Edit\|Write` matcher |
| `docs/catalog/hard-gates.md` | 4 new gate rows: U-10, U-11, S-09, S-10 |
| `docs/catalog/hard-gates.json` | Matching machine-readable rows; total_gates 42→46; universal 9→11; stack_conditional 8→10 |
| `.claude-plugin/plugin.json` | version 2.5.0 → 2.6.0 |
| `.claude-plugin/marketplace.json` | version 2.5.0 → 2.6.0 |
| `RELEASE-NOTES.md` | This entry |
| `docs/PROJECT-PLAN.md` | Phase 12 row added |
| `docs/FEEDBACK.md` | 10 research-derived refinements + Appendix D (5 framework-novel items) |
| `docs/plans/v2-6-0-mechanical-floor.md` | NEW — execute-ready plan |
| `docs/research/v2-6-r{1,2,3,4,5,6}-*.md` | NEW — 6 parallel researcher outputs |
| `docs/research/v2-6-design-research-2026-05-27.md` | NEW — consolidated research with 10 plan refinements + citation re-verification report |
| `docs/notebook-lm-context.md` | NEW — context pack for plugin authorship (NotebookLM-ingestion-shaped) |
| `agents/*.md` (12 files) | Receiving-side `output_files:` + `scope_write:` contract acknowledged in each agent's dispatch-contract section. Closes the recipient half of U-10/U-11 — sub-agents now know to land at declared paths and not retry-loop against denied writes. |
| `skills/cto-mode/SKILL.md` | Dispatching-side: `output_files:` + `scope_write:` documented in dispatch contract section + Builder dispatch template (the CTO now emits the contract; agents now read it). |
| `skills/configure-project-gates/SKILL.md` | Universal floor count 9→11; stack-conditional 8→10; S-09/S-10 activators documented. |
| `skills/using-production-framework/SKILL.md` | SessionStart bootstrap text reflects new floor: U-10 + U-11 added to the always-active enumeration. |
| `CLAUDE.md` | Framework's own Active Gates section updated for the meta-project (universal floor 9→11; stack-conditional 0/8→0/10 with explicit dormancy rationale). |

### Backward compatibility

All 4 new gates are additive. The 12 agent prompts ship in v2.6.0 with the contract acknowledged on the receiving side, so the common path (CTO emits → agent honors) works end-to-end on first session after upgrade. Dispatches that omit `output_files:` or `scope_write:` (e.g., external orchestrators that don't follow cto-mode's dispatch template) continue to function — graceful degradation logs an advisory warning + allows. The legacy `WRITE THE FILE` / `Hand off DONE with file at <path>` dispatch patterns are detected and surfaced as "missing_output_files_declaration" in `trigger-audit.jsonl` for migration nudge. Pre-existing migration files without `-- DEPENDENCY v1` / `-- ACTOR v1` blocks will trigger the new gate on next edit; bypass `PF_BYPASS=mig-precondition-disclosure` for the migration-period.

### Rollback

- **Per-gate:** `PF_BYPASS=<gate-id>` (logs to `bypass-log.jsonl`)
- **v2.6.0-wide:** `touch .framework-state/v2-6-disabled` → hooks no-op the new functions; v2.5 behavior restored
- **Version downgrade:** `/plugin install production-framework@2.5.0`; new state files (`expected-outputs.jsonl`, `mig-dry-apply-pending.jsonl`) ignored by v2.5

### Out of scope (queued for v2.6.x / v2.7)

Per the mechanical-floor filter (FEEDBACK Appendix C), 21 PROMPT-only fixes deferred. v2.6.1 targets agent-verification HYBRID fixes (`DONE_PENDING_VERIFICATION` token, `architect-evidence-coverage`, scope-cut-comment lint); v2.6.2 targets PM/Debugger discipline; v2.6.3 targets tier-selection retune; v2.7 targets `claude-md-design` skill + WebFetch sub-agent-envelope investigation (FEEDBACK §9.5 — new finding 2026-05-27).

### Framework-novel items (FEEDBACK Appendix D)

5 items ship in v2.6 with explicit "framework-original" tagging per ADR-003 Path B (researcher-validated novelty): ACTOR block, Section J table format, mechanical CLAUDE.md drift composite, `DONE_PENDING_VERIFICATION` token name, filesystem-aware `list_migration_slots`. None of these passed strict Path B promotion gates (BINDING N≥5) when audited by the `proposing-patterns` skill on 2026-05-27. They ship with disclosure; formal Path B proposals deferred to v2.7 when verification cycle accrues evidence.

### Honest disclosure

- **WebFetch wall.** Initial finding (FEEDBACK §9.5): all 6 v2.6 researchers hit `anthropic.com` / `arxiv.org` / JS-SPA domain denials. Refined finding from CTO direct-fetch re-verification: the denial is sub-agent-context-specific, not domain-specific. Main session WebFetched 6/10 successfully on the same domains. v2.7 investigation hypothesis: sub-agent contexts inherit a tighter permission envelope than the main session.
- **R1 mechanic correction.** Original Researcher #1 dispatch claimed SubagentStop `decision: "block"` *re-prompts* the subagent. Direct verbatim docs reading (post-hoc CTO re-verification): `block` "prevents the subagent from stopping ... extends its operation" — the reason text is conveyed as continued-operation context, not as a new prompt turn. Functionally equivalent for the §1.1 use case; the framing matters for the retry-exhaustion behavior (max 2 prevent-stop events, then accept stop to avoid infinite extension).
- **Heuristic correlation, not true ID match.** v2.6.0 correlates SubagentStop events to expected-outputs rows via subagent_type + recent-start heuristic (last 30 min). True agent_id correlation (per the Anthropic-documented `agent_id` field on SubagentStop) is captured in the active-agents.jsonl schema but not yet used as the primary match key — v2.7 follow-up per FEEDBACK §14.1.

---

## v2.5.0 (2026-05-17) — IN-DEVELOPMENT

**Theme:** FEEDBACK.md remediation. Closes 9 of 10 framework-fixable items from the 2026-05-17 Acme session (F-2 through F-11; F-1 is project-side debt deferred to Acme Phase 5 Researcher re-dispatch). Plus 2 perm-fix systematic updates (skipWebFetchPreflight + researcher.md route-around discipline) and 1 new structural check (file-scope intersection on Agent dispatch).

**Plan persisted at:** `~/.claude/plans/v2-5-0-feedback-fixes.md`. Ratified decisions D-1 through D-5 (2026-05-17).

### Workstream A — Plan-vs-codebase pre-emit verification (Theme 2, highest leverage)

- **PR-1:** `skills/writing-plans/SKILL.md` — adds "Pre-emit existence checks" section + "Adoption-plan handshake" sub-rule. Verifies dep/RPC/schema-table/test-runner EXISTENCE only — never shape (preserves Builder discipline per STRENGTH-2 + STRENGTH-3). Closes **F-7**.
- **A4:** `evals/triggering/writing-plans-preemit.json` — 15-case behavioral eval set (5 deps-present / 5 deps-absent / 5 adoption-plan).

### Workstream B — Worktree hygiene (Theme 1)

- **PR-2:** Catalog WORKTREE entry gains 4th sub-pattern (HEAD-parity check); `hooks/session-start` captures session-start branch + SHA into `.framework-state/session.json`; `hooks/pre-tool-use` denies Builder dispatch on `session-start-SHA != main-session-current-HEAD-SHA` divergence. Closes **F-6**.
- **PR-3:** `skills/using-production-framework/SKILL.md` inlines worktree caveats so SessionStart context surfaces them eagerly. Closes **F-10**.
- **PR-4:** `agents/builder.md` documents the hardcoded `isolation: worktree` + workaround (dispatch via `general-purpose` agent type with documented commit-body trade-off; do NOT remove the hardcoded isolation).

### Workstream C — Predicate retunes + tool-channel discrimination (Theme 3a)

- **PR-5:** `docs/catalog/hard-gates.md`:
  - `researcher-anchor-visual-verification` (C-15): EXCLUDES clause for technical/architectural research keywords (database, queue, retrieval algorithm, observability, infrastructure, encryption, scheduling, RAG, embeddings, cache, migration, RPC, hook, gate, index, partition, replication) + new `bound_target` sub-field (`domain`, `scope`). Closes **F-3**.
  - `tier-selection-on-task-shape` (C-01): `input_source NOT IN (system_notification, task_notification, system_reminder)` EXCLUDES. Implementation at `hooks/user-prompt-submit` (PR-12). Closes **F-8**.
- **PR-7:** `agents/researcher.md` — new "Browser tool channel discipline + research routing" section. Channel-routing decision table (5 rows mapping research target type → tool channel) + anti-pattern callout for "browser-for-everything" over-generalization + Write-denied recovery discipline. Closes **F-11** + perm-fix B-researcher.

### Workstream D — Parallel-dispatch safety (Theme 4, NEW structural check)

- **PR-8:** `skills/cycle-selection/SKILL.md` Pattern A section adds "File-scope intersection rule" — producer-edit-in-flight on shared substrate file BLOCKS concurrent dispatch with overlapping required-read scope.
- **PR-9:** `hooks/pre-tool-use` adds `check_file_scope_intersection` + `record_agent_start` functions; `.framework-state/active-agents.jsonl` tracks scope declarations; non-empty intersection between new dispatch's `scope_read` and in-flight `scope_write` → BLOCKED with diagnostic. `skills/cto-mode/SKILL.md` documents the new dispatch contract (`scope_write:` + `scope_read:` declarations at top of dispatch prompt). Graceful degradation: dispatches without scope declarations skip the check (advisory log; pre-v2.5.0 agent prompts continue to function). Closes **F-4**.
- **Citations for D3 new surface (4 sources):** `docs/research/file-scope-manifest-citations.md` — Anthropic *Effective context engineering for AI agents* (BINDING, PRINCIPLE fit on isolation + file-artifact substrate), CrewAI `Task.context` + `Task.output_file` (STRONG, LITERAL fit), LangGraph StateGraph + TypedDict state (WEAK, STRUCTURAL fit), AutoGen RoutedAgent + TypeSubscription (WEAK, PRINCIPLE fit). CLAUDE.md binding-rule + `enterprise-research-first` N≥3 rule both satisfied.

### Workstream E — Parallel-reconciliation auto-load (Theme 3b)

- **PR-10:** `hooks/subagent-stop` (NEW script + registered in `hooks.json` under `SubagentStop` event) — on each sub-agent completion, counts completions in the last 10-minute window; if ≥2, writes `.framework-state/pending-reconciliation.jsonl` marker AND injects `parallel-reconciliation` skill body reference into next CTO turn via `hookSpecificOutput.additionalContext`. `skills/parallel-reconciliation/SKILL.md` updated with auto-load contract.
- **PR-11:** Catalog `parallel-reconciliation` (C-04) escalated from `warn` (max 3) to `block` (no cap). State_when adds `.framework-state/pending-reconciliation.jsonl` unresolved-entry condition. Together: closes **F-9** (warn-tier silent-skip was structurally undiscoverable per FEEDBACK).

### Workstream F — Misc retunes

- **PR-12:** `hooks/user-prompt-submit` filter extended:
  - Matches `<task-notification>` events (was `<system-reminder>` only) — closes **F-8** (system-event filter complement to PR-5 catalog state_when).
  - New continuation-prompt filter: regex match on `yes / ok / okay / continue / go / sure / yep / proceed / carry on / do it / keep going / do as you recommend / make the decision end-to-end`, anchored at start of prompt body. Filtered prompts do NOT update `last_user_prompt_at`, so the timestamp comparison in pre-tool-use's tier-selection gate keeps passing — effective per-session tier-verdict cache. Closes **F-2**.
  - Catalog `tier-selection-on-task-shape` state_when updated to document the predicate refinements.
- **PR-14:** `skills/writing-plans/SKILL.md` adds "Dispatch model — agent type selection" section. Recommends `production-framework:architect` or `general-purpose` for writing-plans dispatch; explicitly warns against `Plan` built-in agent type (read-only by contract; 15+ min agent-time waste per F-5). Closes **F-5**.

### Workstream G — Permission systematic fixes (NEW; surfaced mid-cycle)

Three blockers surfaced during the v2.5.0 Researcher dispatches (3 failed attempts to gather D3 citations). User-authorized fix:

- **Perm-fix A — `skipWebFetchPreflight: true`** in `~/.claude/settings.json`. Bypasses Claude Code's built-in WebFetch blocklist on `anthropic.com` (the binding-citation domain). Single global flag; user authorized the trade-off explicitly.
- **Perm-fix B-researcher** (folded into PR-7): `agents/researcher.md` channel-routing table includes Anthropic-via-local-manifest preference, raw-GitHub markdown fallback for JS-SPA docs sites (`langchain-ai.github.io`, `openai.github.io`), and Write-denied inline-content-return discipline.
- **Perm-fix B-heavy-read — PR-15:** `skills/heavy-read-dispatch/SKILL.md` adds "Known dispatch blockers" section documenting all 3 perm-fix-B route-arounds at the skill body level. Every Researcher dispatch invoked through this skill picks them up automatically.

### FEEDBACK + memory updates

- **F-11 entry added to Acme's `framework-plugin-feedback.md`** — formal entry documenting the Researcher tool-channel over-generalization that surfaced during v2.5.0 plan review. Cites the predicate (F-3) vs tool-channel (F-11) split.
- **4 memory entries written** to the framework-dev memory directory: v2.5.0 release scope, Builder discipline preservation rule, skill-creator-for-skill-edits directive, subagent research blockers (3 distinct blockers + workarounds).

### Deferred to v2.5.1

- **PR-6 — pre-tool-use enforcement of `researcher-anchor-visual-verification` with `updatedInput` injection of `bound_target.domain`.** The high-leverage F-3 close is already achieved via PR-5 (catalog EXCLUDES + bound_target field) + PR-7 (researcher.md channel-routing + anti-pattern callout). PR-6 is the third-layer hook enforcement — useful for hardening but not blocking for v2.5.0.
- **Per-agent `scope_write` / `scope_read` declarations** — updating each of the 12 agent prompts to declare scope at the top of their template, enabling PR-9's file-scope intersection check to fire on all dispatches. The hook's graceful-degradation branch tolerates missing declarations until the agents are updated.
- **Citation manifest update** — folding the 4 file-scope citations into `docs/research/sp-anthropic-citation-manifest.md` Part 2 as a new §2.x entry. Citations are durably documented in `docs/research/file-scope-manifest-citations.md` for v2.5.0 release; manifest folding is a maintenance task.

### Files changed

| Path | Type | PR(s) |
|---|---|---|
| `.claude-plugin/plugin.json` | version bump | release pack |
| `.claude-plugin/marketplace.json` | version bump | release pack |
| `docs/catalog/hard-gates.md` | 4 catalog rows touched (C-01, C-04, C-15, C-18) | PR-5, PR-11, PR-2 |
| `agents/builder.md` | isolation section added | PR-4 |
| `agents/researcher.md` | tool-channel section added | PR-7 |
| `hooks/session-start` | session-start SHA capture added | PR-2 |
| `hooks/pre-tool-use` | HEAD-parity gate + file-scope intersection check + record_agent_start | PR-2, PR-9 |
| `hooks/user-prompt-submit` | extended filter (task-notification + continuations) | PR-12 |
| `hooks/subagent-stop` | NEW script | PR-10 |
| `hooks/hooks.json` | SubagentStop registration | PR-10 |
| `skills/writing-plans/SKILL.md` | Dispatch model + Pre-emit existence checks sections | PR-14, PR-1 |
| `skills/heavy-read-dispatch/SKILL.md` | Known dispatch blockers section | PR-15 |
| `skills/using-production-framework/SKILL.md` | Worktree caveats section | PR-3 |
| `skills/cycle-selection/SKILL.md` | File-scope intersection rule under Pattern A | PR-8 |
| `skills/cto-mode/SKILL.md` | Dispatch contract section (scope_write + scope_read) | PR-9 |
| `skills/parallel-reconciliation/SKILL.md` | Auto-load contract note | PR-10 |
| `evals/triggering/writing-plans-preemit.json` | NEW eval set (15 cases) | PR-1 |
| `RELEASE-NOTES.md` | this entry | release pack |

### v2.5.0 design constraints (carry forward)

The release preserves three Builder-discipline constraints documented in the plan as load-bearing:

1. **No auto-fix branches added to Builder anywhere in v2.5.0.** STRENGTH-2 (Builder caught 9 mechanical bugs inline) + STRENGTH-3 (3 zero-false-positive NEEDS_CONTEXT escalations) depend on Builder strictness; auto-fix would un-mask all 4 of v2.5.0's failure-mode themes.
2. **PR-1 verifies existence only — no function body shape, no signatures, no type shapes.** The Builder catches shape bugs at execution time; pre-emit shape verification would erode the safety net.
3. **`isolation: worktree` stays hardcoded in `agents/builder.md`.** The HEAD-parity gate (PR-2) is the correct F-6 fix; relaxing the isolation default would create a lazy-bypass path.

These constraints persist into v2.5.1 and beyond unless re-evaluated with pressure-test evidence.

---

## v2.4.0 (2026-05-17) — IN-DEVELOPMENT

**Pivot release.** Cancels Phase 10 (the 2026-05-12 ADR-008-through-017 + B1-B9 cycle plan) in favor of a structural rewrite: convert the framework's ~30 universal HARD-GATEs into a per-project configurable catalog with a meta-skill that selects which gates fit each project.

**Motivation:**
- F-V40 — feedback log accumulates `Proposed fix: HARD-GATE` recommendations but has no mechanism converting them into enforced gates per project. Plugin updates lag real-world friction by months; per-project pain shapes are squashed into one global default.
- Acme 2026-05-15+ feedback (F-V7, F-V15, F-V17, F-V29, F-V31, F-V33, F-V34, F-V39, WORKTREE) overflowed the Phase 10 plan within 4 days of it being drafted. Phase 10's direct prompt-edit approach didn't scale.
- Empirical signal: Acme sessions used only ~5 of 36 available skills; HARD-GATEs in prose were skipped while hook-enforced gates were honored.

**Three-researcher design ratification (2026-05-17):**
- Trigger format: Lefthook + Claude Code hooks hybrid — flat list, regex tool matcher, glob file pattern, optional bash predicate. 4/4 use-case-fit-pass frameworks; 6-7/9 enterprise consensus. See `docs/research/configure-project-gates-trigger-format-2026-05-17.md`.
- Severity/enforcement: 3-mode `block / warn / audit` with per-gate severity tier (`critical / standard / friction`). 5/5 enterprise policy engines (Sentinel, OPA, Pod Security Admission, ESLint, AWS Config). See `docs/research/configure-project-gates-deny-vs-warn-2026-05-17.md`.
- Phase enforcement: RATIFIES ADR-012 (skill-layer enforcement at cto-mode + cycle-state.md substrate). 9/9 enterprise consensus on coordinator-layer placement; 0/9 use runtime-hook layer. See `docs/research/configure-project-gates-phase-enforcement-2026-05-17.md`.

**Universal floor (9 gates, hardcoded — cannot be disabled):**
1. Evidence-before-completion (verification Iron Law)
2. No-fix-without-root-cause (debugger Iron Law)
3. N≥3 enterprise citation rule
4. Active-gates configuration fresh (NEW — session-start reminder)
5. heavy-read-dispatch (no main-session reads >3 files)
6. gate-3-production-check Iron Law
7. Builder empty-diff self-attestation
8. No PII in audit logs / log emission paths
9. Data-Loss Disclosure on irreversible migrations

**Stack-conditional (8 gates, auto-activated by STACK-PATTERNS):**
- Tenancy model declared (multi-tenant)
- FORCE RLS / non-owning role
- Cache-key tenant-scoping
- Cross-tenant safeguards (7-layer)
- Audit-trail mandatory fields
- Browser-driven verification on UI
- RLS-aware migration phase classification
- SLO/SLI contract for production surface

**Configurable (25 gates, project-selectable via configure-project-gates):**
- All current skill/agent HARD-GATEs not in the floor
- All FEEDBACK.md `HARD-GATE` proposals (F-V7/15/17/22/23/24/26/28/29/30/31/34/35/37/39 + Items 1/3/5/6/7/8/9/10/12 + WORKTREE)

**New artifacts:**
- `docs/catalog/hard-gates.md` — the 42-row catalog (source of truth for configure-project-gates)
- `skills/configure-project-gates/SKILL.md` — the meta-skill that reads catalog + project context → writes active-gates.yaml + CLAUDE.md
- `.framework-state/active-gates.yaml` schema — per-project runtime configuration the hook reads
- `.framework-state/decision-log.jsonl` schema — append-only audit of every deny + bypass for drift mining

**Hook changes:**
- `pre-tool-use` reads `.framework-state/active-gates.yaml` and enforces only listed configurable gates (universal floor always fires regardless of file).
- New deny/warn distinction per-gate; warn auto-escalates to block after max_per_session threshold.
- All bypasses log to `.framework-state/decision-log.jsonl` for retrospective mining.

**Cancelled artifacts (from Phase 10):**
- ADRs 008-017 (10) — converted to catalog entries
- Build cycles B1-B9 — replaced by single configure-project-gates implementation
- B1 (citation re-verification) — partially completed inside research-dispatch-3 (Airflow/Temporal/Argo/Magentic-One re-verified via primary WebFetch)

**Plugin-version impact:** MINOR per CLAUDE.md versioning matrix.
- New skill (configure-project-gates) → MINOR
- New template section (catalog schema) → MINOR
- Hook contract: additive — existing tier-selection/destructive-ops/dep-add gates unchanged; new gates layer on. NOT MAJOR.

**Bootstrap deviation declared:** the configure-project-gates skill that should run at session start for every project is itself the artifact being shipped this release. Initial implementation is hand-curated; once shipped, the next release can be configured by configure-project-gates against the framework's own FEEDBACK log.

---

## v2.3.0 (2026-05-10)

Closes three internal-consistency findings surfaced by user inspection of the framework's own dispatch contract. Adds the Producer-Consumer Convention. Reframes tier-selection's axis basis. Lands the greenfield onboarding guide.

**Skill body:**
- `cycle-selection`: new "Producer-Consumer Convention (Pattern A / Pattern B)" section. Pattern A = three-pass with producer revision (Tier 3 default); Pattern B = sequential, no revision (Tier 2 default). Per-phase mapping table covers Build phase 3, Build phase 4, Refactor phase 1-2, Migration phase 1-2, Security-Audit phase 1-2.
- `cycle-selection`: Build cycle phase 3 changed from `architect + researcher (parallel)` to three-pass `architect (pass 1) → researcher → architect (pass 2, finalize)` (F-V23). Same shape applied to Refactor phase 1-2 and Migration phase 1-2. Build phase 4 (Database Engineer + Security and Compliance) and Security-Audit phase 1-2 (Security and Compliance + Researcher) updated to reference the Pattern A / Pattern B convention by tier (F-V25).
- `tier-selection`: new "What axis the triggers actually rate" section. Reframes the trigger list as a blast-radius fast-path lookup. Explicitly assigns skill-domain (which specialists to dispatch) to `cycle-selection`'s territory. Defers reversibility to the architecture-doc stage. Trigger list rows unchanged (F-V24).
- `heavy-read-dispatch`: Tier 3 architecture row updated to match the three-pass — Researcher absorbs heavy enterprise reads between Architect pass 1 and pass 2; the skill's context-discipline value is preserved.

**New artifacts:**
- `docs/onboarding-greenfield.md` — post-install setup guide for fresh-clone projects. Sister to `docs/onboarding-brownfield.md`. Walks reader from install → first-project init → tiny-feature smoke test in roughly 15 minutes. Structure follows N≥3 consensus from 11 enterprise/OSS dev-tool onboarding patterns.
- `docs/research/cycle-taxonomy-industry-sdlc-2026-05-10.md` — closes 8-cycle citation gap. N=9 industry-methodology consensus (ITIL 4 / Google SRE / DORA / DevOps lifecycle / AWS Well-Architected / Jira / SAFe / Azure Boards / ISO 12207).
- `docs/research/cycle-taxonomy-ai-frameworks-2026-05-10.md` — 5/8 cycles AI-cited; 3 gaps closed by industry sister doc (Security-Audit, Postmortem, Migration).
- `docs/research/tier-classification-risk-frameworks-2026-05-10.md` — 12 frameworks surveyed; 9/12 multi-axis; Likelihood × Impact binding pair N=5; skill-domain N=0 as a tier axis.
- `docs/research/tier-classification-ai-frameworks-2026-05-10.md` — 10 frameworks surveyed; 8/10 separate required-specialism from scope; reversibility N=0 in AI-framework territory.
- `docs/research/greenfield-onboarding-2026-05-10.md` — 11 frameworks surveyed; consensus TOC carries 11 sections appearing in N≥3.

**README:**
- Filled `<YOUR_FORK_URL>` placeholder with the actual repository URL.
- Added Prerequisites section (Claude Code, Git, Bash on Windows, no third-party runtime deps).
- Added Smoke Test section (post-install verification).

**Empirical findings closed (3):**
- F-V23 — Architect/Researcher dispatch ordering: three internal sources prescribed three different orderings; resolved by adopting three-pass shape.
- F-V24 — tier-selection axis was framed as skill-domain but research says skill-domain has zero precedent as a tier axis.
- F-V25 — Two more parallel-without-feedback idiosyncrasies in Build phase 4 and Security-Audit phase 1.

No hook contract changes. No agent dispatch shape changes. Minor bump per CLAUDE.md versioning policy ("new convention" = minor).

---

## v2.2.0 (2026-05-09)

Consolidated upgrade closing every empirical finding from real-world use plus the implementable layers of the v2.2 design (ADR-006). Replaces the prior v2.1.1 production fix / v2.2.0 split per user direction 2026-05-09 ("incorporate as many fixes as we can, why not just fix everything?").

**Hook fixes:**
- Windows path normalization in `pre-tool-use` docs/ auto-allow (F-V13). Backslash paths now match the same case-statement as forward-slash paths.
- Sub-agent tier-selection inheritance via `SUBAGENT_TYPE` (F-V20). When a sub-agent dispatch occurs and the parent already passed tier-selection, the gate inherits the parent's verdict instead of re-firing per sub-agent. Strength preservation: blocking semantic at parent layer is untouched; only redundant per-sub-agent re-fire is suppressed.
- System-reminder events no longer reset `last_user_prompt_at` (F-V9 sub-fix A2). System reminders (TodoWrite, deferred-tools notifications) used to re-arm the tier-selection gate; now they don't.
- MCP tool calls logged to `trigger-audit.jsonl` as `event: mcp_tool_call` (ADR-006 R2). Frequency + scope data for MCP failure pattern mining.

**Agent contracts:**
- Builder dispatch contract requires explicit `EXECUTE` verb + `scope: code | verdict | analysis | docs` declaration (F-V7 + F-V10). Ambiguous "execute the plan" phrasing produced empty-diff silent failures; the new contract is unambiguous.
- Builder reports `EMPTY_DIFF_FLAG: true` when scope=code but no files changed (D1). Self-attested honesty signal; QA's Stage 1 REJECT (D5) is the independent verifier.
- Researcher must verify final-Write file existence at the declared path before reporting DONE (D3). Catches silent path-typo failures.
- Debugger profiler-mode requires baseline instrumentation before optimization (D4). Mirrors the Debug-cycle no-fix-without-root-cause Iron Law for performance work.
- QA Stage 1 returns REJECT when scope=code and the diff shows zero files changed (D5). Empty diffs surface immediately, not after merge.

**Skill body:**
- `dispatching-parallel-agents`: foreground vs background subsection with decision table (F-V18). Future agents stop re-deriving the answer from scratch.
- `browser-driven-verification`: Common Recovery section with 4 failure modes (F-V8 + R1 + R3). Lock-fail recovery, MCP server-restart-as-first-line.
- `rls-aware-migrations`: Common Recovery section (R1). Schema-state mismatch, permission-denied, drop-with-dependents, deadlock recovery paths.
- `finishing-a-development-branch`: Common Recovery section (R1). Push divergence, hook failure, merge conflict, gh-pr 404 recovery paths.
- `enterprise-research-first`: Common Recovery section (R1). WebFetch denial, sparse search results, mirror-as-source, stale-citation recovery paths.

**New artifacts:**
- `docs/onboarding-brownfield.md` — onboarding guide for projects with existing patterns docs / ADR conventions (F-V17). CONFIG path indirection is the load-bearing primitive.
- `scripts/measurement.sh` — session-derived metrics emitter (M1 + M2). Project-agnostic; emits JSON to stdout for piping to project's observability layer.
- `evals/regression/` — regression test manifests for closed findings (release-discipline Gate 3). Eight test manifests + README.

**Discipline:**
- New `docs/release-discipline.md` contract — four pre-release gates: dogfood, cross-platform, regression-per-finding, citation-manifest current. Effective from v2.1.1+ (now v2.2.0+ since the split was dropped).
- Citation manifest extended with rows for D1-D5, A2, R1-R3, M1-M2, F-V13, F-V17, F-V18, F-V20, and the release-discipline contract itself.

**Empirical findings closed (9):**
- F-V7 — Builder dispatch verb ambiguity
- F-V8 — Per-tool Common Recovery prose absent
- F-V9 sub-fix A2 only — system-reminder filter (A1 stays OPEN; needs FM-12 mitigation)
- F-V10 — Builder silent-DONE empty-diff
- F-V13 — Windows path-separator bug in docs/ auto-allow
- F-V17 — Brownfield onboarding doc missing
- F-V18 — Foreground/background guidance missing
- F-V20 — Hook-side sub-agent inheritance missing
- F-V22 — Resolved by clarifying F-V11's deferred status

**Empirical findings deferred with rationale:**
F-V9 A1 (cycle-state.md cooperation; FM-12 risk unresolved); F-V11 (verification skill rewrite; needs decision on what replaces lines 110-112); F-V12 (fast-path threshold; needs WS4 default-deny spec); D2 (depends on F-V11); F-V14, F-V15, F-V16 (need cross-project signal / research cycles); F-V19, F-V21 (depend on F-V20 reproduction or are CC-side); FD-03 (parked).

**Bootstrap deviation declared:** Builder broken (F-V21); this release implemented via main-session edits, not Builder dispatch. Future releases run via dogfooded Builder dispatch once Builder is reliable.

---

## v2.1.0 (2026-04-30)

### New skill: `heavy-read-dispatch` + CONFIG path indirection

Closes two findings surfaced by Acme first-real-use (F-V5, F-V6).

**F-V6 — heavy-read-dispatch skill** (the more load-bearing of the two)
- New skill at `skills/heavy-read-dispatch/SKILL.md`. Trigger: task requires reading >3 files of source material to produce a single deliverable (audit, doc generation, codebase survey, pattern catalog, STACK-PATTERNS bootstrap).
- Action: dispatch a `production-framework:researcher` sub-agent BEFORE the first read. Main session never burns context on background reads.
- Orthogonal to `tier-selection`: tier scales execution rigor; heavy-read-dispatch scales context. A Tier 1 doc-generation task that reads 10+ files still goes through a sub-agent.
- HARD-GATE marker: ignoring this returns the framework to v1's CTO-does-everything-in-main-context anti-pattern (the failure mode v2 was forked to escape).
- Citations: Anthropic Agent Tool docs, Anthropic *Effective context engineering*, v2 forking rationale, LangGraph/AutoGen/CrewAI N=3 enterprise consensus, framework's existing output-discipline (≤30-line returns) as the input-discipline counterpart.
- Listed in `using-production-framework` "What Loads Lazily" + cross-referenced from `cto-mode` Checklist Step 1.
- **Empirical evidence:** Acme first-real-use, 2026-04-30 — LLM correctly picked Tier 1 per literal rules but read v1 STACK-PATTERNS + v2 template + audit memory + CLAUDE.md in main context to produce a 439-line doc. Rule-compliant by letter; defeated v2's design intent. F-V6 logged + closed in same release.

**F-V5 — CONFIG path indirection for `PROJECT-PLAN.md`**
- `scripts/structural-check.sh` `check_incident_logged()`: now reads `CONFIG.yaml > file_paths.project_plan` first, falls back to convention `docs/PROJECT-PLAN.md`. Projects with an existing plan file at a different path (e.g. `docs/ACME-PLAN.md`) point CONFIG at it; the structural check follows.
- `using-production-framework` Shared Context section: declares the indirection rule once — every reference to `docs/PROJECT-PLAN.md` in any skill / agent prompt / template means "the CONFIG-declared path."
- `cto-mode` Checklist Steps 2 + 6: replaced literal `docs/PROJECT-PLAN.md` with the CONFIG-indirection phrasing.
- Origin: Acme first-real-use redirected `file_paths.project_plan` to `docs/ACME-PLAN.md` because the convention path was an unfilled v1 template; would have left structural-check + skills reading the empty stub instead of the real plan.

No hook contract changes. No agent dispatch shape changes. Minor bump per CLAUDE.md versioning policy ("new skill" = minor).

## v2.0.3 (2026-04-30)

### Trigger-audit instrumentation

Added passive observability for trigger-fidelity audit (Phase E5 step 9 substrate). Every Skill, Agent/Task, and UserPromptSubmit event is now appended as a single JSON line to `.framework-state/trigger-audit.jsonl` in the active project.

- **`hooks/pre-tool-use`** — added `log_invocation()` helper; matches `Skill` and `Agent`/`Task` tool calls and writes `{"timestamp":"...","event":"skill|agent","name":"<skill-or-subagent>"}`. Narrow payload (no Edit/Write/Bash bodies).
- **`hooks/user-prompt-submit`** — extended to also append `{"timestamp":"...","event":"prompt_received","prefix":"<first 200 chars, JSON-escaped>"}`.
- **`hooks/hooks.json`** — `PreToolUse` matcher extended from `Edit|Write|Bash|Skill` to `Edit|Write|Bash|Skill|Agent` so Agent calls reach the script.

No gating semantics changed. The Post-Mortem agent can mine this log for trigger drift (skills that co-fire on the same prompt → possible description overlap; skills that never fire → stale trigger language).

## v2.0.2 (2026-04-30)

### `pre-tool-use` gate-logic fix

The "if either timestamp is empty, allow" branch was unintentionally swallowing the deny case. The intent was to allow when state is uninitialized (no user prompt yet); the actual behavior was to allow whenever `tier_selection_invoked_at` was empty — i.e., always-allow on the very situation the gate exists to catch.

Fix: the early-exit now checks ONLY `last_user_prompt_at`. If a user prompt has fired AND tier-selection hasn't been invoked at or after it, the hook denies as designed.

Verified: Write to `test.md` after a task-shape prompt with no tier-selection invocation now returns `permissionDecision: deny` correctly.

## v2.0.1 (2026-04-30)

### Hook plumbing fixes (post-v2.0.0 verification)

Three defects surfaced during Phase E5 verification on Windows; all fixed.

- **`hooks/user-prompt-submit.sh` → `hooks/user-prompt-submit`** (renamed extensionless). The `run-hook.cmd` polyglot wrapper expects extensionless filenames per its own line 7–9 convention; the `.sh` extension caused the script to be unresolved at runtime. `last_user_prompt_at` is now populated on every user prompt.
- **`hooks/pre-tool-use.sh` → `hooks/pre-tool-use`** (renamed extensionless). Same defect class. The D-A gate is now functional.
- **`hooks/run-hook.cmd`** — added a "hook script not found" diagnostic. When a registered hook's target file is missing, the wrapper now exits non-zero with a clear stderr message instead of swallowing the failure (closes Issue 4 from verification: silent hook failure mode).

No skill or agent body changes. Verification chain (steps 3-4 of `docs/plans/phase-e5-verification-2026-04-30.md`) now reaches the `permissionDecision: deny` JSON path correctly.

## v2.0.0 (2026-04-30)

**First release** of production-framework v2 — a Claude Code plugin forked from Superpowers 5.0.7 (Jesse Vincent, MIT). Adds a CTO-mode orchestrator + 12 specialist sub-agents + 8 execution cycles + production-readiness primitives on top of the SP skill cascade.

### Architecture

- **Forked from Superpowers 5.0.7** — full attribution preserved in `.claude-plugin/plugin.json` `credits` block. SP's 18 skills carry through unchanged.
- **CTO mode + 12 specialist agents** — entry-session adopts CTO orchestrator role; dispatches Architect, Researcher, Builder, QA, Database Engineer, Security/Compliance, SRE/DevOps, Code Reviewer, Debugger, Post-Mortem, Product Manager, UX/Design as standing roles. Each agent's prompt is research-grounded against ≥3 enterprise/OSS frameworks per agent-design research artifacts at `docs/research/agent-design-*.md`.
- **6/6 Opus/Sonnet model matrix** — per SP "least-powerful-model" precedent (`subagent-driven-development/SKILL.md` lines 87–101).

### Skills (36 total = 18 SP-inherited + 18 PF v2)

**Foundational (3):**
- `enterprise-research-first` — N≥3 binding-research-before-design (9/9 enterprise consensus)
- `seven-validation-questions` — pre-execution Tier 2/3 plan gate (Y-Statement format)
- `gate-3-production-check` — 19-dimension production-readiness gate (17 enterprise sources)

**Pass 2 NEW (6 — surfaced by v1-feedback audit Phase 5):**
- `browser-driven-verification` — Playwright as UI/timing-bug verification primitive (5/5 BINDING wait-for-condition)
- `incident-response` — live-fire 5-phase spine (Detect → Triage → Contain → Mitigate → Resolve+Handoff) with rollback-as-first-Contain HARD-GATE
- `parallel-reconciliation` — closing primitive paired with `dispatching-parallel-agents` (5/7 BINDING; verdict-precedence ladder)
- `find-similar-implementations` — 4-step codebase-similarity search before any new helper/component (11/11 BINDING)
- `implementation-decision-log` — append-only decision log between PROJECT-PLAN (phase grain) and STACK-PATTERNS (pattern grain); Microsoft Engineering Playbook 1:1 analog
- `fix-time-hash-check` — advisory pre-fix hash-dedup against PROJECT-PLAN incident table (8/8 BINDING; Rollbar + Datadog corroborate v1 normalization grammar verbatim)

**Wave-3 derived (2):**
- `writing-handover` — rolling-single-doc default cadence (5/9 BINDING; replaces v1 per-wave-immutable; conditional override via `qa_cadence: per-wave`)
- `triage` — bug-shape-prompt routing classifier (Anthropic *Building Effective Agents* routing pattern); pre-condition for `tier-selection` per D-A bundle

**v1 carryforward (2 — un-deferred from v2.1 per ADR-001 G3 amendment + ADR-003):**
- `proposing-patterns` — pattern-registry proposal flow with **dual-path ingest** (Path A: ≥3 distinct incident hashes; Path B: BINDING `enterprise-research-first` + use-case-fit passed)
- `ratify-pattern` — user-gated 6-mechanical-gate ratification + `postpone` 4th disposition (Rust RFC FCP-aligned)

**Originally-planned (5):**
- `regression-scope` — bounded-blast-radius primitive for QA Stage 2
- `rls-aware-migrations` — Postgres migration phase pattern (gh-ost / pgRoll / pt-osc 3/3); FORCE RLS HARD-GATE; client-shape-aware
- `tenant-isolation` — silo/pool/bridge classification + 4-layer checklist (data + cache + log + job-boundary)
- `audit-trail` — 9-field schema + append-only enforcement (NIST AU-2/3/9/11 + ASVS V7 + SOC 2 CC7.2)
- `slo-sli-contracts` — 4 golden signals + multi-window multi-burn-rate alerts + Error Budget Policy

### Hook contract — D-A bundle (NEW; per ADR-002)

**`PreToolUse` hook gates Edit/Write/Bash on 5 disciplines:**

1. `tier-selection` — task-shape prompts must invoke before Edit/Write/Bash
2. Destructive-ops — `rm -rf`, `git reset --hard`, `git push --force`, `DROP TABLE`, `TRUNCATE`, `--no-verify`
3. Phase-break — `Write` to `src/**` requires PROJECT-PLAN current-phase marker
4. Critical-finding-blocks-next-phase — `Write` to `src/**` blocked when CRITICAL findings open
5. Dep-add — `npm/pnpm/yarn/bun add|install` requires Tool-Selection-Chain prefix in prior turn

**Three-tier bypass grammar:** `PF_BYPASS=<rule-id>` per-rule | `PF_BYPASS_ALL=1` + `PF_BYPASS_REASON` session-wide | `.framework-state/PF_GATES_DISABLED` project-level kill switch. All bypasses logged append-only to `.framework-state/bypass-log.jsonl` (Post-Mortem mines for repeat patterns).

**Mechanism:** `permissionDecision: "deny"` JSON form per Anthropic SDK Permissions docs (NOT exit-code-2 — known Claude Code bugs #13744, #36071, #40580 make exit-2 unreliable on Edit/Write matchers).

**Replication of PF v1 Rule #43 STRENGTH (audit Item 41):** PF v1's incident-loop is triple-enforced (`MACHINE(script:structural-check.sh:check_incident_logged) + RULE(agent:deputy) + RULE(agent:post-mortem)`) — described in audit as "the most carefully engineered subsystem in v1." D-A bundle replicates the shape for 5 more rules.

### Architecture Decision Records

- ADR-001 — 7-gap-decisions (G3 amended 2026-04-30: UN-DEFER `proposing-patterns` + `ratify-pattern` from v2.1 to v2.0.x)
- ADR-002 — Hook-Gating Architecture (D-A bundle scope; per-rule recommendation table; bypass grammar)
- ADR-003 — Broadened Pattern Ingest (Path A + Path B dual-path per `proposing-patterns` Wave 2 R-1)

### Phase 6 research (Pass 2 grounding) — 14 artifacts

All under `docs/research/` — full sources inventory + verbatim citations + K/N consensus + R-numbered recommendations per artifact. Total ~3500 lines of cited research feeding the 18 PF v2 skills + 9 amendments + 3 ADRs.

### v1 feedback audit (Phase 5)

`docs/audits/v1-feedback-vs-v2-2026-04-30.md` — 36 items audited; 11 clusters; 6 architectural decisions surfaced (D-A through D-F). Closes 35 of 36 items in v2.0; Item 33 (truncated, likely `stop-debug-scan`) deferred pending user clarification.

### Compatibility

- Claude Code (primary target)
- Cursor (inherits SP cursor support)
- Codex (inherits SP codex support)
- OpenCode (inherits SP opencode support)
- GitHub Copilot CLI (inherits SP copilot support)

### Known issues

- D19 console-errors-clean dimension has no deterministic grep — Playwright execution is sole enforcement. Documented in skill body.
- D-A hook bundle requires Claude Code with `permissionDecision: "deny"` JSON support (verified working on CC 2.1.x; older versions may fall back to permissive — document `min-cc-version` per project's Stack Config).

---

# Superpowers Release Notes (inherited)

## v5.0.7 (2026-03-31)

### GitHub Copilot CLI Support

- **SessionStart context injection** — Copilot CLI v1.0.11 added support for `additionalContext` in sessionStart hook output. The session-start hook now detects the `COPILOT_CLI` environment variable and emits the SDK-standard `{ "additionalContext": "..." }` format, giving Copilot CLI users the full superpowers bootstrap at session start. (Original fix by @culinablaz in PR #910)
- **Tool mapping** — added `references/copilot-tools.md` with the full Claude Code to Copilot CLI tool equivalence table
- **Skill and README updates** — added Copilot CLI to the `using-superpowers` skill's platform instructions and README installation section

### OpenCode Fixes

- **Skills path consistency** — the bootstrap text no longer advertises a misleading `configDir/skills/superpowers/` path that didn't match the runtime path. The agent should use the native `skill` tool, not navigate to files by path. Tests now use consistent paths derived from a single source of truth. (#847, #916)
- **Bootstrap as user message** — moved bootstrap injection from `experimental.chat.system.transform` to `experimental.chat.messages.transform`, prepending to the first user message instead of adding a system message. Avoids token bloat from system messages repeated every turn (#750) and fixes compatibility with Qwen and other models that break on multiple system messages (#894).

## v5.0.6 (2026-03-24)

### Inline Self-Review Replaces Subagent Review Loops

The subagent review loop (dispatching a fresh agent to review plans/specs) doubled execution time (~25 min overhead) without measurably improving plan quality. Regression testing across 5 versions with 5 trials each showed identical quality scores regardless of whether the review loop ran.

- **brainstorming** — replaced Spec Review Loop (subagent dispatch + 3-iteration cap) with inline Spec Self-Review checklist: placeholder scan, internal consistency, scope check, ambiguity check
- **writing-plans** — replaced Plan Review Loop (subagent dispatch + 3-iteration cap) with inline Self-Review checklist: spec coverage, placeholder scan, type consistency
- **writing-plans** — added explicit "No Placeholders" section defining plan failures (TBD, vague descriptions, undefined references, "similar to Task N")
- Self-review catches 3-5 real bugs per run in ~30s instead of ~25 min, with comparable defect rates to the subagent approach

### Brainstorm Server

- **Session directory restructured** — the brainstorm server session directory now contains two peer subdirectories: `content/` (HTML files served to the browser) and `state/` (events, server-info, pid, log). Previously, server state and user interaction data were stored alongside served content, making them accessible over HTTP. The `screen_dir` and `state_dir` paths are both included in the server-started JSON. (Reported by 吉田仁)

### Bug Fixes

- **Owner-PID lifecycle fixes** — the brainstorm server's owner-PID monitoring had two bugs causing false shutdowns within 60 seconds: (1) EPERM from cross-user PIDs (Tailscale SSH, etc.) was treated as "process dead", and (2) on WSL the grandparent PID resolves to a short-lived subprocess that exits before the first lifecycle check. Fixed by treating EPERM as "alive" and validating the owner PID at startup — if it's already dead, monitoring is disabled and the server relies on the 30-minute idle timeout. This also removes the Windows/MSYS2-specific carve-out from `start-server.sh` since the server now handles it generically. (#879)
- **writing-skills** — corrected false claim that SKILL.md frontmatter supports "only two fields"; now says "two required fields" and links to the agentskills.io specification for all supported fields (PR #882 by @arittr)

### Codex App Compatibility

- **codex-tools** — added named agent dispatch mapping documenting how to translate Claude Code's named agent types to Codex's `spawn_agent` with worker roles (PR #647 by @arittr)
- **codex-tools** — added environment detection and Codex App finishing sections for worktree-aware skills (by @arittr)
- **Design spec** — added Codex App compatibility design spec (PRI-823) covering read-only environment detection, worktree-safe skill behavior, and sandbox fallback patterns (by @arittr)

## v5.0.5 (2026-03-17)

### Bug Fixes

- **Brainstorm server ESM fix** — renamed `server.js` → `server.cjs` so the brainstorming server starts correctly on Node.js 22+ where the root `package.json` `"type": "module"` caused `require()` to fail. (PR #784 by @sarbojitrana, fixes #774, #780, #783)
- **Brainstorm owner-PID on Windows** — skip PID lifecycle monitoring on Windows/MSYS2 where the PID namespace is invisible to Node.js, preventing the server from self-terminating after 60 seconds. (#770, docs from PR #768 by @lucasyhzlu-debug)
- **stop-server.sh reliability** — verify the server process actually died before reporting success. SIGTERM + 2s wait + SIGKILL fallback. (#723)

### Changed

- **Execution handoff** — restore user choice between subagent-driven and inline execution after plan writing. Subagent-driven is recommended but no longer mandatory.

## v5.0.4 (2026-03-16)

### Review Loop Refinements

Dramatically reduces token usage and speeds up spec and plan reviews by eliminating unnecessary review passes and tightening reviewer focus.

- **Single whole-plan review** — plan reviewer now reviews the complete plan in one pass instead of chunk-by-chunk. Removed all chunk-related concepts (`## Chunk N:` headings, 1000-line chunk limits, per-chunk dispatch).
- **Raised the bar for blocking issues** — both spec and plan reviewer prompts now include a "Calibration" section: only flag issues that would cause real problems during implementation. Minor wording, stylistic preferences, and formatting quibbles should not block approval.
- **Reduced max review iterations** — from 5 to 3 for both spec and plan review loops. If the reviewer is calibrated correctly, 3 rounds is plenty.
- **Streamlined reviewer checklists** — spec reviewer trimmed from 7 categories to 5; plan reviewer from 7 to 4. Removed formatting-focused checks (task syntax, chunk size) in favor of substance (buildability, spec alignment).

### OpenCode

- **One-line plugin install** — OpenCode plugin now auto-registers the skills directory via a `config` hook. No symlinks or `skills.paths` config needed. Install is just adding one line to `opencode.json`. (PR #753)
- **Added `package.json`** so OpenCode can install superpowers as an npm package from git.

### Bug Fixes

- **Verify server actually stopped** — `stop-server.sh` now confirms the process is dead before reporting success. SIGTERM + 2s wait + SIGKILL fallback. Reports failure if the process survives. (PR #751)
- **Generic agent language** — brainstorm companion waiting page now says "the agent" instead of "Claude".

## v5.0.3 (2026-03-15)

### Cursor Support

- **Cursor hooks** — added `hooks/hooks-cursor.json` with Cursor's camelCase format (`sessionStart`, `version: 1`) and updated `.cursor-plugin/plugin.json` to reference it. Fixed platform detection in `session-start` to check `CURSOR_PLUGIN_ROOT` first (Cursor may also set `CLAUDE_PLUGIN_ROOT`). (Based on PR #709)

### Bug Fixes

- **Stop firing SessionStart hook on `--resume`** — the startup hook was re-injecting context on resumed sessions, which already have the context in their conversation history. The hook now fires only on `startup`, `clear`, and `compact`.
- **Bash 5.3+ hook hang** — replaced heredoc (`cat <<EOF`) with `printf` in `hooks/session-start`. Fixes indefinite hang on macOS with Homebrew bash 5.3+ caused by a bash regression with large variable expansion in heredocs. (#572, #571)
- **POSIX-safe hook script** — replaced `${BASH_SOURCE[0]:-$0}` with `$0` in `hooks/session-start`. Fixes "Bad substitution" error on Ubuntu/Debian where `/bin/sh` is dash. (#553)
- **Portable shebangs** — replaced `#!/bin/bash` with `#!/usr/bin/env bash` in all shell scripts. Fixes execution on NixOS, FreeBSD, and macOS with Homebrew bash where `/bin/bash` is outdated or missing. (#700)
- **Brainstorm server on Windows** — auto-detect Windows/Git Bash (`OSTYPE=msys*`, `MSYSTEM`) and switch to foreground mode, fixing silent server failure caused by `nohup`/`disown` process reaping. (#737)
- **Codex docs fix** — replaced deprecated `collab` flag with `multi_agent` in Codex documentation. (PR #749)

## v5.0.2 (2026-03-11)

### Zero-Dependency Brainstorm Server

**Removed all vendored node_modules — server.js is now fully self-contained**

- Replaced Express/Chokidar/WebSocket dependencies with zero-dependency Node.js server using built-in `http`, `fs`, and `crypto` modules
- Removed ~1,200 lines of vendored `node_modules/`, `package.json`, and `package-lock.json`
- Custom WebSocket protocol implementation (RFC 6455 framing, ping/pong, proper close handshake)
- Native `fs.watch()` file watching replaces Chokidar
- Full test suite: HTTP serving, WebSocket protocol, file watching, and integration tests

### Brainstorm Server Reliability

- **Auto-exit after 30 minutes idle** — server shuts down when no clients are connected, preventing orphaned processes
- **Owner process tracking** — server monitors the parent harness PID and exits when the owning session dies
- **Liveness check** — skill verifies server is responsive before reusing an existing instance
- **Encoding fix** — proper `<meta charset="utf-8">` on served HTML pages

### Subagent Context Isolation

- All delegation skills (brainstorming, dispatching-parallel-agents, requesting-code-review, subagent-driven-development, writing-plans) now include context isolation principle
- Subagents receive only the context they need, preventing context window pollution

## v5.0.1 (2026-03-10)

### Agentskills Compliance

**Brainstorm-server moved into skill directory**

- Moved `lib/brainstorm-server/` → `skills/brainstorming/scripts/` per the [agentskills.io](https://agentskills.io) specification
- All `${CLAUDE_PLUGIN_ROOT}/lib/brainstorm-server/` references replaced with relative `scripts/` paths
- Skills are now fully portable across platforms — no platform-specific env vars needed to locate scripts
- `lib/` directory removed (was the last remaining content)

### New Features

**Gemini CLI extension**

- Native Gemini CLI extension support via `gemini-extension.json` and `GEMINI.md` at repo root
- `GEMINI.md` @imports `using-superpowers` skill and tool mapping table at session start
- Gemini CLI tool mapping reference (`skills/using-superpowers/references/gemini-tools.md`) — translates Claude Code tool names (Read, Write, Edit, Bash, etc.) to Gemini CLI equivalents (read_file, write_file, replace, etc.)
- Documents Gemini CLI limitations: no subagent support, skills fall back to `executing-plans`
- Extension root at repo root for cross-platform compatibility (avoids Windows symlink issues)
- Install instructions added to README

### Improvements

**Multi-platform brainstorm server launch**

- Per-platform launch instructions in visual-companion.md: Claude Code (default mode), Codex (auto-foreground via `CODEX_CI`), Gemini CLI (`--foreground` with `is_background`), and fallback for other environments
- Server now writes startup JSON to `$SCREEN_DIR/.server-info` so agents can find the URL and port even when stdout is hidden by background execution

**Brainstorm server dependencies bundled**

- `node_modules` vendored into the repo so the brainstorm server works immediately on fresh plugin installs without requiring `npm` at runtime
- Removed `fsevents` from bundled deps (macOS-only native binary; chokidar falls back gracefully without it)
- Fallback auto-install via `npm install` if `node_modules` is missing

**OpenCode tool mapping fix**

- `TodoWrite` → `todowrite` (was incorrectly mapped to `update_plan`); verified against OpenCode source

### Bug Fixes

**Windows/Linux: single quotes break SessionStart hook** (#577, #529, #644, PR #585)

- Single quotes around `${CLAUDE_PLUGIN_ROOT}` in hooks.json fail on Windows (cmd.exe doesn't recognize single quotes as path delimiters) and on Linux (single quotes prevent variable expansion)
- Fix: replaced single quotes with escaped double quotes — works across macOS bash, Windows cmd.exe, Windows Git Bash, and Linux, with and without spaces in paths
- Verified on Windows 11 (NT 10.0.26200.0) with Claude Code 2.1.72 and Git for Windows

**Brainstorming spec review loop skipped** (#677)

- The spec review loop (dispatch spec-document-reviewer subagent, iterate until approved) existed in the prose "After the Design" section but was missing from the checklist and process flow diagram
- Since agents follow the diagram and checklist more reliably than prose, the spec review step was being skipped entirely
- Added step 7 (spec review loop) to the checklist and corresponding nodes to the dot graph
- Tested with `claude --plugin-dir` and `claude-session-driver`: worker now correctly dispatches the reviewer

**Cursor install command** (PR #676)

- Fixed Cursor install command in README: `/plugin-add` → `/add-plugin` (confirmed via Cursor 2.5 release announcement)

**User review gate in brainstorming** (#565)

- Added explicit user review step between spec completion and writing-plans handoff
- User must approve the spec before implementation planning begins
- Checklist, process flow, and prose updated with the new gate

**Session-start hook emits context only once per platform**

- Hook now detects whether it's running in Claude Code or another platform
- Emits `hookSpecificOutput` for Claude Code, `additional_context` for others — prevents double context injection

**Linting fix in token analysis script**

- `except:` → `except Exception:` in `tests/claude-code/analyze-token-usage.py`

### Maintenance

**Removed dead code**

- Deleted `lib/skills-core.js` and its test (`tests/opencode/test-skills-core.js`) — unused since February 2026
- Removed skills-core existence check from `tests/opencode/test-plugin-loading.sh`

### Community

- @karuturi — Claude Code official marketplace install instructions (PR #610)
- @mvanhorn — session-start hook dual-emit fix, OpenCode tool mapping fix
- @daniel-graham — linting fix for bare except
- PR #585 author — Windows/Linux hooks quoting fix

---

## v5.0.0 (2026-03-09)

### Breaking Changes

**Specs and plans directory restructured**

- Specs (brainstorming output) now save to `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`
- Plans (writing-plans output) now save to `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md`
- User preferences for spec/plan locations override these defaults
- All internal skill references, test files, and example paths updated to match
- Migration: move existing files from `docs/plans/` to new locations if desired

**Subagent-driven development mandatory on capable harnesses**

Writing-plans no longer offers a choice between subagent-driven and executing-plans. On harnesses with subagent support (Claude Code, Codex), subagent-driven-development is required. Executing-plans is reserved for harnesses without subagent capability, and now tells the user that Superpowers works better on a subagent-capable platform.

**Executing-plans no longer batches**

Removed the "execute 3 tasks then stop for review" pattern. Plans now execute continuously, stopping only for blockers.

**Slash commands deprecated**

`/brainstorm`, `/write-plan`, and `/execute-plan` now show deprecation notices pointing users to the corresponding skills. Commands will be removed in the next major release.

### New Features

**Visual brainstorming companion**

Optional browser-based companion for brainstorming sessions. When a topic would benefit from visuals, the brainstorming skill offers to show mockups, diagrams, comparisons, and other content in a browser window alongside terminal conversation.

- `lib/brainstorm-server/` — WebSocket server with browser helper library, session management scripts, and dark/light themed frame template ("Superpowers Brainstorming" with GitHub link)
- `skills/brainstorming/visual-companion.md` — Progressive disclosure guide for server workflow, screen authoring, and feedback collection
- Brainstorming skill adds a visual companion decision point to its process flow: after exploring project context, the skill evaluates whether upcoming questions involve visual content and offers the companion in its own message
- Per-question decision: even after accepting, each question is evaluated for whether browser or terminal is more appropriate
- Integration tests in `tests/brainstorm-server/`

**Document review system**

Automated review loops for spec and plan documents using subagent dispatch:

- `skills/brainstorming/spec-document-reviewer-prompt.md` — Reviewer checks completeness, consistency, architecture, and YAGNI
- `skills/writing-plans/plan-document-reviewer-prompt.md` — Reviewer checks spec alignment, task decomposition, file structure, and file size
- Brainstorming dispatches spec reviewer after writing the design doc
- Writing-plans includes chunk-based plan review loop after each section
- Review loops repeat until approved or escalate after 5 iterations
- End-to-end tests in `tests/claude-code/test-document-review-system.sh`
- Design spec and implementation plan in `docs/superpowers/`

**Architecture guidance across the skill pipeline**

Design-for-isolation and file-size-awareness guidance added to brainstorming, writing-plans, and subagent-driven-development:

- **Brainstorming** — New sections: "Design for isolation and clarity" (clear boundaries, well-defined interfaces, independently testable units) and "Working in existing codebases" (follow existing patterns, targeted improvements only)
- **Writing-plans** — New "File Structure" section: map out files and responsibilities before defining tasks. New "Scope Check" backstop: catch multi-subsystem specs that should have been decomposed during brainstorming
- **SDD implementer** — New "Code Organization" section (follow plan's file structure, report concerns about growing files) and "When You're in Over Your Head" escalation guidance
- **SDD code quality reviewer** — Now checks architecture, unit decomposition, plan conformance, and file growth
- **Spec/plan reviewers** — Architecture and file size added to review criteria
- **Scope assessment** — Brainstorming now assesses whether a project is too large for a single spec. Multi-subsystem requests are flagged early and decomposed into sub-projects, each with its own spec → plan → implementation cycle

**Subagent-driven development improvements**

- **Model selection** — Guidance for choosing model capability by task type: cheap models for mechanical implementation, standard for integration, capable for architecture and review
- **Implementer status protocol** — Subagents now report DONE, DONE_WITH_CONCERNS, BLOCKED, or NEEDS_CONTEXT. Controller handles each status appropriately: re-dispatching with more context, upgrading model capability, breaking tasks apart, or escalating to human

### Improvements

**Instruction priority hierarchy**

Added explicit priority ordering to using-superpowers:

1. User's explicit instructions (CLAUDE.md, AGENTS.md, direct requests) — highest priority
2. Superpowers skills — override default system behavior
3. Default system prompt — lowest priority

If CLAUDE.md or AGENTS.md says "don't use TDD" and a skill says "always use TDD," the user's instructions win.

**SUBAGENT-STOP gate**

Added `<SUBAGENT-STOP>` block to using-superpowers. Subagents dispatched for specific tasks now skip the skill instead of activating the 1% rule and invoking full skill workflows.

**Multi-platform improvements**

- Codex tool mapping moved to progressive disclosure reference file (`references/codex-tools.md`)
- Platform Adaptation pointer added so non-Claude-Code platforms can find tool equivalents
- Plan headers now address "agentic workers" instead of "Claude" specifically
- Collab feature requirement documented in `docs/README.codex.md`

**Writing-plans template updates**

- Plan steps now use checkbox syntax (`- [ ] **Step N:**`) for progress tracking
- Plan header references both subagent-driven-development and executing-plans with platform-aware routing

---

## v4.3.1 (2026-02-21)

### Added

**Cursor support**

Superpowers now works with Cursor's plugin system. Includes a `.cursor-plugin/plugin.json` manifest and Cursor-specific installation instructions in the README. The SessionStart hook output now includes an `additional_context` field alongside the existing `hookSpecificOutput.additionalContext` for Cursor hook compatibility.

### Fixed

**Windows: Restored polyglot wrapper for reliable hook execution (#518, #504, #491, #487, #466, #440)**

Claude Code's `.sh` auto-detection on Windows was prepending `bash` to the hook command, breaking execution. The fix:

- Renamed `session-start.sh` to `session-start` (extensionless) so auto-detection doesn't interfere
- Restored `run-hook.cmd` polyglot wrapper with multi-location bash discovery (standard Git for Windows paths, then PATH fallback)
- Exits silently if no bash is found rather than erroring
- On Unix, the wrapper runs the script directly via `exec bash`
- Uses POSIX-safe `dirname "$0"` path resolution (works on dash/sh, not just bash)

This fixes SessionStart failures on Windows with spaces in paths, missing WSL, `set -euo pipefail` fragility on MSYS, and backslash mangling.

## v4.3.0 (2026-02-12)

This fix should dramatically improve superpowers skills compliance and should reduce the chances of Claude entering its native plan mode unintentionally.

### Changed

**Brainstorming skill now enforces its workflow instead of describing it**

Models were skipping the design phase and jumping straight to implementation skills like frontend-design, or collapsing the entire brainstorming process into a single text block. The skill now uses hard gates, a mandatory checklist, and a graphviz process flow to enforce compliance:

- `<HARD-GATE>`: no implementation skills, code, or scaffolding until design is presented and user approves
- Explicit checklist (6 items) that must be created as tasks and completed in order
- Graphviz process flow with `writing-plans` as the only valid terminal state
- Anti-pattern callout for "this is too simple to need a design" — the exact rationalization models use to skip the process
- Design section sizing based on section complexity, not project complexity

**Using-superpowers workflow graph intercepts EnterPlanMode**

Added an `EnterPlanMode` intercept to the skill flow graph. When the model is about to enter Claude's native plan mode, it checks whether brainstorming has happened and routes through the brainstorming skill instead. Plan mode is never entered.

### Fixed

**SessionStart hook now runs synchronously**

Changed `async: true` to `async: false` in hooks.json. When async, the hook could fail to complete before the model's first turn, meaning using-superpowers instructions weren't in context for the first message.

## v4.2.0 (2026-02-05)

### Breaking Changes

**Codex: Replaced bootstrap CLI with native skill discovery**

The `superpowers-codex` bootstrap CLI, Windows `.cmd` wrapper, and related bootstrap content file have been removed. Codex now uses native skill discovery via `~/.agents/skills/superpowers/` symlink, so the old `use_skill`/`find_skills` CLI tools are no longer needed.

Installation is now just clone + symlink (documented in INSTALL.md). No Node.js dependency required. The old `~/.codex/skills/` path is deprecated.

### Fixes

**Windows: Fixed Claude Code 2.1.x hook execution (#331)**

Claude Code 2.1.x changed how hooks execute on Windows: it now auto-detects `.sh` files in commands and prepends `bash`. This broke the polyglot wrapper pattern because `bash "run-hook.cmd" session-start.sh` tries to execute the `.cmd` file as a bash script.

Fix: hooks.json now calls session-start.sh directly. Claude Code 2.1.x handles the bash invocation automatically. Also added .gitattributes to enforce LF line endings for shell scripts (fixes CRLF issues on Windows checkout).

**Windows: SessionStart hook runs async to prevent terminal freeze (#404, #413, #414, #419)**

The synchronous SessionStart hook blocked the TUI from entering raw mode on Windows, freezing all keyboard input. Running the hook async prevents the freeze while still injecting superpowers context.

**Windows: Fixed O(n^2) `escape_for_json` performance**

The character-by-character loop using `${input:$i:1}` was O(n^2) in bash due to substring copy overhead. On Windows Git Bash this took 60+ seconds. Replaced with bash parameter substitution (`${s//old/new}`) which runs each pattern as a single C-level pass — 7x faster on macOS, dramatically faster on Windows.

**Codex: Fixed Windows/PowerShell invocation (#285, #243)**

- Windows doesn't respect shebangs, so directly invoking the extensionless `superpowers-codex` script triggered an "Open with" dialog. All invocations now prefixed with `node`.
- Fixed `~/` path expansion on Windows — PowerShell doesn't expand `~` when passed as an argument to `node`. Changed to `$HOME` which expands correctly in both bash and PowerShell.

**Codex: Fixed path resolution in installer**

Used `fileURLToPath()` instead of manual URL pathname parsing to correctly handle paths with spaces and special characters on all platforms.

**Codex: Fixed stale skills path in writing-skills**

Updated `~/.codex/skills/` reference (deprecated) to `~/.agents/skills/` for native discovery.

### Improvements

**Worktree isolation now required before implementation**

Added `using-git-worktrees` as a required skill for both `subagent-driven-development` and `executing-plans`. Implementation workflows now explicitly require setting up an isolated worktree before starting work, preventing accidental work directly on main.

**Main branch protection softened to require explicit consent**

Instead of prohibiting main branch work entirely, the skills now allow it with explicit user consent. More flexible while still ensuring users are aware of the implications.

**Simplified installation verification**

Removed `/help` command check and specific slash command list from verification steps. Skills are primarily invoked by describing what you want to do, not by running specific commands.

**Codex: Clarified subagent tool mapping in bootstrap**

Improved documentation of how Codex tools map to Claude Code equivalents for subagent workflows.

### Tests

- Added worktree requirement test for subagent-driven-development
- Added main branch red flag warning test
- Fixed case sensitivity in skill recognition test assertions

---

## v4.1.1 (2026-01-23)

### Fixes

**OpenCode: Standardized on `plugins/` directory per official docs (#343)**

OpenCode's official documentation uses `~/.config/opencode/plugins/` (plural). Our docs previously used `plugin/` (singular). While OpenCode accepts both forms, we've standardized on the official convention to avoid confusion.

Changes:
- Renamed `.opencode/plugin/` to `.opencode/plugins/` in repo structure
- Updated all installation docs (INSTALL.md, README.opencode.md) across all platforms
- Updated test scripts to match

**OpenCode: Fixed symlink instructions (#339, #342)**

- Added explicit `rm` before `ln -s` (fixes "file already exists" errors on reinstall)
- Added missing skills symlink step that was absent from INSTALL.md
- Updated from deprecated `use_skill`/`find_skills` to native `skill` tool references

---

## v4.1.0 (2026-01-23)

### Breaking Changes

**OpenCode: Switched to native skills system**

Superpowers for OpenCode now uses OpenCode's native `skill` tool instead of custom `use_skill`/`find_skills` tools. This is a cleaner integration that works with OpenCode's built-in skill discovery.

**Migration required:** Skills must be symlinked to `~/.config/opencode/skills/superpowers/` (see updated installation docs).

### Fixes

**OpenCode: Fixed agent reset on session start (#226)**

The previous bootstrap injection method using `session.prompt({ noReply: true })` caused OpenCode to reset the selected agent to "build" on first message. Now uses `experimental.chat.system.transform` hook which modifies the system prompt directly without side effects.

**OpenCode: Fixed Windows installation (#232)**

- Removed dependency on `skills-core.js` (eliminates broken relative imports when file is copied instead of symlinked)
- Added comprehensive Windows installation docs for cmd.exe, PowerShell, and Git Bash
- Documented proper symlink vs junction usage for each platform

**Claude Code: Fixed Windows hook execution for Claude Code 2.1.x**

Claude Code 2.1.x changed how hooks execute on Windows: it now auto-detects `.sh` files in commands and prepends `bash `. This broke the polyglot wrapper pattern because `bash "run-hook.cmd" session-start.sh` tries to execute the .cmd file as a bash script.

Fix: hooks.json now calls session-start.sh directly. Claude Code 2.1.x handles the bash invocation automatically. Also added .gitattributes to enforce LF line endings for shell scripts (fixes CRLF issues on Windows checkout).

---

## v4.0.3 (2025-12-26)

### Improvements

**Strengthened using-superpowers skill for explicit skill requests**

Addressed a failure mode where Claude would skip invoking a skill even when the user explicitly requested it by name (e.g., "subagent-driven-development, please"). Claude would think "I know what that means" and start working directly instead of loading the skill.

Changes:
- Updated "The Rule" to say "Invoke relevant or requested skills" instead of "Check for skills" - emphasizing active invocation over passive checking
- Added "BEFORE any response or action" - the original wording only mentioned "response" but Claude would sometimes take action without responding first
- Added reassurance that invoking a wrong skill is okay - reduces hesitation
- Added new red flag: "I know what that means" → Knowing the concept ≠ using the skill

**Added explicit skill request tests**

New test suite in `tests/explicit-skill-requests/` that verifies Claude correctly invokes skills when users request them by name. Includes single-turn and multi-turn test scenarios.

## v4.0.2 (2025-12-23)

### Fixes

**Slash commands now user-only**

Added `disable-model-invocation: true` to all three slash commands (`/brainstorm`, `/execute-plan`, `/write-plan`). Claude can no longer invoke these commands via the Skill tool—they're restricted to manual user invocation only.

The underlying skills (`superpowers:brainstorming`, `superpowers:executing-plans`, `superpowers:writing-plans`) remain available for Claude to invoke autonomously. This change prevents confusion when Claude would invoke a command that just redirects to a skill anyway.

## v4.0.1 (2025-12-23)

### Fixes

**Clarified how to access skills in Claude Code**

Fixed a confusing pattern where Claude would invoke a skill via the Skill tool, then try to Read the skill file separately. The `using-superpowers` skill now explicitly states that the Skill tool loads skill content directly—no need to read files.

- Added "How to Access Skills" section to `using-superpowers`
- Changed "read the skill" → "invoke the skill" in instructions
- Updated slash commands to use fully qualified skill names (e.g., `superpowers:brainstorming`)

**Added GitHub thread reply guidance to receiving-code-review** (h/t @ralphbean)

Added a note about replying to inline review comments in the original thread rather than as top-level PR comments.

**Added automation-over-documentation guidance to writing-skills** (h/t @EthanJStark)

Added guidance that mechanical constraints should be automated, not documented—save skills for judgment calls.

## v4.0.0 (2025-12-17)

### New Features

**Two-stage code review in subagent-driven-development**

Subagent workflows now use two separate review stages after each task:

1. **Spec compliance review** - Skeptical reviewer verifies implementation matches spec exactly. Catches missing requirements AND over-building. Won't trust implementer's report—reads actual code.

2. **Code quality review** - Only runs after spec compliance passes. Reviews for clean code, test coverage, maintainability.

This catches the common failure mode where code is well-written but doesn't match what was requested. Reviews are loops, not one-shot: if reviewer finds issues, implementer fixes them, then reviewer checks again.

Other subagent workflow improvements:
- Controller provides full task text to workers (not file references)
- Workers can ask clarifying questions before AND during work
- Self-review checklist before reporting completion
- Plan read once at start, extracted to TodoWrite

New prompt templates in `skills/subagent-driven-development/`:
- `implementer-prompt.md` - Includes self-review checklist, encourages questions
- `spec-reviewer-prompt.md` - Skeptical verification against requirements
- `code-quality-reviewer-prompt.md` - Standard code review

**Debugging techniques consolidated with tools**

`systematic-debugging` now bundles supporting techniques and tools:
- `root-cause-tracing.md` - Trace bugs backward through call stack
- `defense-in-depth.md` - Add validation at multiple layers
- `condition-based-waiting.md` - Replace arbitrary timeouts with condition polling
- `find-polluter.sh` - Bisection script to find which test creates pollution
- `condition-based-waiting-example.ts` - Complete implementation from real debugging session

**Testing anti-patterns reference**

`test-driven-development` now includes `testing-anti-patterns.md` covering:
- Testing mock behavior instead of real behavior
- Adding test-only methods to production classes
- Mocking without understanding dependencies
- Incomplete mocks that hide structural assumptions

**Skill test infrastructure**

Three new test frameworks for validating skill behavior:

`tests/skill-triggering/` - Validates skills trigger from naive prompts without explicit naming. Tests 6 skills to ensure descriptions alone are sufficient.

`tests/claude-code/` - Integration tests using `claude -p` for headless testing. Verifies skill usage via session transcript (JSONL) analysis. Includes `analyze-token-usage.py` for cost tracking.

`tests/subagent-driven-dev/` - End-to-end workflow validation with two complete test projects:
- `go-fractals/` - CLI tool with Sierpinski/Mandelbrot (10 tasks)
- `svelte-todo/` - CRUD app with localStorage and Playwright (12 tasks)

### Major Changes

**DOT flowcharts as executable specifications**

Rewrote key skills using DOT/GraphViz flowcharts as the authoritative process definition. Prose becomes supporting content.

**The Description Trap** (documented in `writing-skills`): Discovered that skill descriptions override flowchart content when descriptions contain workflow summaries. Claude follows the short description instead of reading the detailed flowchart. Fix: descriptions must be trigger-only ("Use when X") with no process details.

**Skill priority in using-superpowers**

When multiple skills apply, process skills (brainstorming, debugging) now explicitly come before implementation skills. "Build X" triggers brainstorming first, then domain skills.

**brainstorming trigger strengthened**

Description changed to imperative: "You MUST use this before any creative work—creating features, building components, adding functionality, or modifying behavior."

### Breaking Changes

**Skill consolidation** - Six standalone skills merged:
- `root-cause-tracing`, `defense-in-depth`, `condition-based-waiting` → bundled in `systematic-debugging/`
- `testing-skills-with-subagents` → bundled in `writing-skills/`
- `testing-anti-patterns` → bundled in `test-driven-development/`
- `sharing-skills` removed (obsolete)

### Other Improvements

- **render-graphs.js** - Tool to extract DOT diagrams from skills and render to SVG
- **Rationalizations table** in using-superpowers - Scannable format including new entries: "I need more context first", "Let me explore first", "This feels productive"
- **docs/testing.md** - Guide to testing skills with Claude Code integration tests

---

## v3.6.2 (2025-12-03)

### Fixed

- **Linux Compatibility**: Fixed polyglot hook wrapper (`run-hook.cmd`) to use POSIX-compliant syntax
  - Replaced bash-specific `${BASH_SOURCE[0]:-$0}` with standard `$0` on line 16
  - Resolves "Bad substitution" error on Ubuntu/Debian systems where `/bin/sh` is dash
  - Fixes #141

---

## v3.5.1 (2025-11-24)

### Changed

- **OpenCode Bootstrap Refactor**: Switched from `chat.message` hook to `session.created` event for bootstrap injection
  - Bootstrap now injects at session creation via `session.prompt()` with `noReply: true`
  - Explicitly tells the model that using-superpowers is already loaded to prevent redundant skill loading
  - Consolidated bootstrap content generation into shared `getBootstrapContent()` helper
  - Cleaner single-implementation approach (removed fallback pattern)

---

## v3.5.0 (2025-11-23)

### Added

- **OpenCode Support**: Native JavaScript plugin for OpenCode.ai
  - Custom tools: `use_skill` and `find_skills`
  - Message insertion pattern for skill persistence across context compaction
  - Automatic context injection via chat.message hook
  - Auto re-injection on session.compacted events
  - Three-tier skill priority: project > personal > superpowers
  - Project-local skills support (`.opencode/skills/`)
  - Shared core module (`lib/skills-core.js`) for code reuse with Codex
  - Automated test suite with proper isolation (`tests/opencode/`)
  - Platform-specific documentation (`docs/README.opencode.md`, `docs/README.codex.md`)

### Changed

- **Refactored Codex Implementation**: Now uses shared `lib/skills-core.js` ES module
  - Eliminates code duplication between Codex and OpenCode
  - Single source of truth for skill discovery and parsing
  - Codex successfully loads ES modules via Node.js interop

- **Improved Documentation**: Rewrote README to explain problem/solution clearly
  - Removed duplicate sections and conflicting information
  - Added complete workflow description (brainstorm → plan → execute → finish)
  - Simplified platform installation instructions
  - Emphasized skill-checking protocol over automatic activation claims

---

## v3.4.1 (2025-10-31)

### Improvements

- Optimized superpowers bootstrap to eliminate redundant skill execution. The `using-superpowers` skill content is now provided directly in session context, with clear guidance to use the Skill tool only for other skills. This reduces overhead and prevents the confusing loop where agents would execute `using-superpowers` manually despite already having the content from session start.

## v3.4.0 (2025-10-30)

### Improvements

- Simplified `brainstorming` skill to return to original conversational vision. Removed heavyweight 6-phase process with formal checklists in favor of natural dialogue: ask questions one at a time, then present design in 200-300 word sections with validation. Keeps documentation and implementation handoff features.

## v3.3.1 (2025-10-28)

### Improvements

- Updated `brainstorming` skill to require autonomous recon before questioning, encourage recommendation-driven decisions, and prevent agents from delegating prioritization back to humans.
- Applied writing clarity improvements to `brainstorming` skill following Strunk's "Elements of Style" principles (omitted needless words, converted negative to positive form, improved parallel construction).

### Bug Fixes

- Clarified `writing-skills` guidance so it points to the correct agent-specific personal skill directories (`~/.claude/skills` for Claude Code, `~/.codex/skills` for Codex).

## v3.3.0 (2025-10-28)

### New Features

**Experimental Codex Support**
- Added unified `superpowers-codex` script with bootstrap/use-skill/find-skills commands
- Cross-platform Node.js implementation (works on Windows, macOS, Linux)
- Namespaced skills: `superpowers:skill-name` for superpowers skills, `skill-name` for personal
- Personal skills override superpowers skills when names match
- Clean skill display: shows name/description without raw frontmatter
- Helpful context: shows supporting files directory for each skill
- Tool mapping for Codex: TodoWrite→update_plan, subagents→manual fallback, etc.
- Bootstrap integration with minimal AGENTS.md for automatic startup
- Complete installation guide and bootstrap instructions specific to Codex

**Key differences from Claude Code integration:**
- Single unified script instead of separate tools
- Tool substitution system for Codex-specific equivalents
- Simplified subagent handling (manual work instead of delegation)
- Updated terminology: "Superpowers skills" instead of "Core skills"

### Files Added
- `.codex/INSTALL.md` - Installation guide for Codex users
- `.codex/superpowers-bootstrap.md` - Bootstrap instructions with Codex adaptations
- `.codex/superpowers-codex` - Unified Node.js executable with all functionality

**Note:** Codex support is experimental. The integration provides core superpowers functionality but may require refinement based on user feedback.

## v3.2.3 (2025-10-23)

### Improvements

**Updated using-superpowers skill to use Skill tool instead of Read tool**
- Changed skill invocation instructions from Read tool to Skill tool
- Updated description: "using Read tool" → "using Skill tool"
- Updated step 3: "Use the Read tool" → "Use the Skill tool to read and run"
- Updated rationalization list: "Read the current version" → "Run the current version"

The Skill tool is the proper mechanism for invoking skills in Claude Code. This update corrects the bootstrap instructions to guide agents toward the correct tool.

### Files Changed
- Updated: `skills/using-superpowers/SKILL.md` - Changed tool references from Read to Skill

## v3.2.2 (2025-10-21)

### Improvements

**Strengthened using-superpowers skill against agent rationalization**
- Added EXTREMELY-IMPORTANT block with absolute language about mandatory skill checking
  - "If even 1% chance a skill applies, you MUST read it"
  - "You do not have a choice. You cannot rationalize your way out."
- Added MANDATORY FIRST RESPONSE PROTOCOL checklist
  - 5-step process agents must complete before any response
  - Explicit "responding without this = failure" consequence
- Added Common Rationalizations section with 8 specific evasion patterns
  - "This is just a simple question" → WRONG
  - "I can check files quickly" → WRONG
  - "Let me gather information first" → WRONG
  - Plus 5 more common patterns observed in agent behavior

These changes address observed agent behavior where they rationalize around skill usage despite clear instructions. The forceful language and pre-emptive counter-arguments aim to make non-compliance harder.

### Files Changed
- Updated: `skills/using-superpowers/SKILL.md` - Added three layers of enforcement to prevent skill-skipping rationalization

## v3.2.1 (2025-10-20)

### New Features

**Code reviewer agent now included in plugin**
- Added `superpowers:code-reviewer` agent to plugin's `agents/` directory
- Agent provides systematic code review against plans and coding standards
- Previously required users to have personal agent configuration
- All skill references updated to use namespaced `superpowers:code-reviewer`
- Fixes #55

### Files Changed
- New: `agents/code-reviewer.md` - Agent definition with review checklist and output format
- Updated: `skills/requesting-code-review/SKILL.md` - References to `superpowers:code-reviewer`
- Updated: `skills/subagent-driven-development/SKILL.md` - References to `superpowers:code-reviewer`

## v3.2.0 (2025-10-18)

### New Features

**Design documentation in brainstorming workflow**
- Added Phase 4: Design Documentation to brainstorming skill
- Design documents now written to `docs/plans/YYYY-MM-DD-<topic>-design.md` before implementation
- Restores functionality from original brainstorming command that was lost during skill conversion
- Documents written before worktree setup and implementation planning
- Tested with subagent to verify compliance under time pressure

### Breaking Changes

**Skill reference namespace standardization**
- All internal skill references now use `superpowers:` namespace prefix
- Updated format: `superpowers:test-driven-development` (previously just `test-driven-development`)
- Affects all REQUIRED SUB-SKILL, RECOMMENDED SUB-SKILL, and REQUIRED BACKGROUND references
- Aligns with how skills are invoked using the Skill tool
- Files updated: brainstorming, executing-plans, subagent-driven-development, systematic-debugging, testing-skills-with-subagents, writing-plans, writing-skills

### Improvements

**Design vs implementation plan naming**
- Design documents use `-design.md` suffix to prevent filename collisions
- Implementation plans continue using existing `YYYY-MM-DD-<feature-name>.md` format
- Both stored in `docs/plans/` directory with clear naming distinction

## v3.1.1 (2025-10-17)

### Bug Fixes

- **Fixed command syntax in README** (#44) - Updated all command references to use correct namespaced syntax (`/superpowers:brainstorm` instead of `/brainstorm`). Plugin-provided commands are automatically namespaced by Claude Code to avoid conflicts between plugins.

## v3.1.0 (2025-10-17)

### Breaking Changes

**Skill names standardized to lowercase**
- All skill frontmatter `name:` fields now use lowercase kebab-case matching directory names
- Examples: `brainstorming`, `test-driven-development`, `using-git-worktrees`
- All skill announcements and cross-references updated to lowercase format
- This ensures consistent naming across directory names, frontmatter, and documentation

### New Features

**Enhanced brainstorming skill**
- Added Quick Reference table showing phases, activities, and tool usage
- Added copyable workflow checklist for tracking progress
- Added decision flowchart for when to revisit earlier phases
- Added comprehensive AskUserQuestion tool guidance with concrete examples
- Added "Question Patterns" section explaining when to use structured vs open-ended questions
- Restructured Key Principles as scannable table

**Anthropic best practices integration**
- Added `skills/writing-skills/anthropic-best-practices.md` - Official Anthropic skill authoring guide
- Referenced in writing-skills SKILL.md for comprehensive guidance
- Provides patterns for progressive disclosure, workflows, and evaluation

### Improvements

**Skill cross-reference clarity**
- All skill references now use explicit requirement markers:
  - `**REQUIRED BACKGROUND:**` - Prerequisites you must understand
  - `**REQUIRED SUB-SKILL:**` - Skills that must be used in workflow
  - `**Complementary skills:**` - Optional but helpful related skills
- Removed old path format (`skills/collaboration/X` → just `X`)
- Updated Integration sections with categorized relationships (Required vs Complementary)
- Updated cross-reference documentation with best practices

**Alignment with Anthropic best practices**
- Fixed description grammar and voice (fully third-person)
- Added Quick Reference tables for scanning
- Added workflow checklists Claude can copy and track
- Appropriate use of flowcharts for non-obvious decision points
- Improved scannable table formats
- All skills well under 500-line recommendation

### Bug Fixes

- **Re-added missing command redirects** - Restored `commands/brainstorm.md` and `commands/write-plan.md` that were accidentally removed in v3.0 migration
- Fixed `defense-in-depth` name mismatch (was `Defense-in-Depth-Validation`)
- Fixed `receiving-code-review` name mismatch (was `Code-Review-Reception`)
- Fixed `commands/brainstorm.md` reference to correct skill name
- Removed references to non-existent related skills

### Documentation

**writing-skills improvements**
- Updated cross-referencing guidance with explicit requirement markers
- Added reference to Anthropic's official best practices
- Improved examples showing proper skill reference format

## v3.0.1 (2025-10-16)

### Changes

We now use Anthropic's first-party skills system!

## v2.0.2 (2025-10-12)

### Bug Fixes

- **Fixed false warning when local skills repo is ahead of upstream** - The initialization script was incorrectly warning "New skills available from upstream" when the local repository had commits ahead of upstream. The logic now correctly distinguishes between three git states: local behind (should update), local ahead (no warning), and diverged (should warn).

## v2.0.1 (2025-10-12)

### Bug Fixes

- **Fixed session-start hook execution in plugin context** (#8, PR #9) - The hook was failing silently with "Plugin hook error" preventing skills context from loading. Fixed by:
  - Using `${BASH_SOURCE[0]:-$0}` fallback when BASH_SOURCE is unbound in Claude Code's execution context
  - Adding `|| true` to handle empty grep results gracefully when filtering status flags

---

# Superpowers v2.0.0 Release Notes

## Overview

Superpowers v2.0 makes skills more accessible, maintainable, and community-driven through a major architectural shift.

The headline change is **skills repository separation**: all skills, scripts, and documentation have moved from the plugin into a dedicated repository ([obra/superpowers-skills](https://github.com/obra/superpowers-skills)). This transforms superpowers from a monolithic plugin into a lightweight shim that manages a local clone of the skills repository. Skills auto-update on session start. Users fork and contribute improvements via standard git workflows. The skills library versions independently from the plugin.

Beyond infrastructure, this release adds nine new skills focused on problem-solving, research, and architecture. We rewrote the core **using-skills** documentation with imperative tone and clearer structure, making it easier for Claude to understand when and how to use skills. **find-skills** now outputs paths you can paste directly into the Read tool, eliminating friction in the skills discovery workflow.

Users experience seamless operation: the plugin handles cloning, forking, and updating automatically. Contributors find the new architecture makes improving and sharing skills trivial. This release lays the foundation for skills to evolve rapidly as a community resource.

## Breaking Changes

### Skills Repository Separation

**The biggest change:** Skills no longer live in the plugin. They've been moved to a separate repository at [obra/superpowers-skills](https://github.com/obra/superpowers-skills).

**What this means for you:**

- **First install:** Plugin automatically clones skills to `~/.config/superpowers/skills/`
- **Forking:** During setup, you'll be offered the option to fork the skills repo (if `gh` is installed)
- **Updates:** Skills auto-update on session start (fast-forward when possible)
- **Contributing:** Work on branches, commit locally, submit PRs to upstream
- **No more shadowing:** Old two-tier system (personal/core) replaced with single-repo branch workflow

**Migration:**

If you have an existing installation:
1. Your old `~/.config/superpowers/.git` will be backed up to `~/.config/superpowers/.git.bak`
2. Old skills will be backed up to `~/.config/superpowers/skills.bak`
3. Fresh clone of obra/superpowers-skills will be created at `~/.config/superpowers/skills/`

### Removed Features

- **Personal superpowers overlay system** - Replaced with git branch workflow
- **setup-personal-superpowers hook** - Replaced by initialize-skills.sh

## New Features

### Skills Repository Infrastructure

**Automatic Clone & Setup** (`lib/initialize-skills.sh`)
- Clones obra/superpowers-skills on first run
- Offers fork creation if GitHub CLI is installed
- Sets up upstream/origin remotes correctly
- Handles migration from old installation

**Auto-Update**
- Fetches from tracking remote on every session start
- Auto-merges with fast-forward when possible
- Notifies when manual sync needed (branch diverged)
- Uses pulling-updates-from-skills-repository skill for manual sync

### New Skills

**Problem-Solving Skills** (`skills/problem-solving/`)
- **collision-zone-thinking** - Force unrelated concepts together for emergent insights
- **inversion-exercise** - Flip assumptions to reveal hidden constraints
- **meta-pattern-recognition** - Spot universal principles across domains
- **scale-game** - Test at extremes to expose fundamental truths
- **simplification-cascades** - Find insights that eliminate multiple components
- **when-stuck** - Dispatch to right problem-solving technique

**Research Skills** (`skills/research/`)
- **tracing-knowledge-lineages** - Understand how ideas evolved over time

**Architecture Skills** (`skills/architecture/`)
- **preserving-productive-tensions** - Keep multiple valid approaches instead of forcing premature resolution

### Skills Improvements

**using-skills (formerly getting-started)**
- Renamed from getting-started to using-skills
- Complete rewrite with imperative tone (v4.0.0)
- Front-loaded critical rules
- Added "Why" explanations for all workflows
- Always includes /SKILL.md suffix in references
- Clearer distinction between rigid rules and flexible patterns

**writing-skills**
- Cross-referencing guidance moved from using-skills
- Added token efficiency section (word count targets)
- Improved CSO (Claude Search Optimization) guidance

**sharing-skills**
- Updated for new branch-and-PR workflow (v2.0.0)
- Removed personal/core split references

**pulling-updates-from-skills-repository** (new)
- Complete workflow for syncing with upstream
- Replaces old "updating-skills" skill

### Tools Improvements

**find-skills**
- Now outputs full paths with /SKILL.md suffix
- Makes paths directly usable with Read tool
- Updated help text

**skill-run**
- Moved from scripts/ to skills/using-skills/
- Improved documentation

### Plugin Infrastructure

**Session Start Hook**
- Now loads from skills repository location
- Shows full skills list at session start
- Prints skills location info
- Shows update status (updated successfully / behind upstream)
- Moved "skills behind" warning to end of output

**Environment Variables**
- `SUPERPOWERS_SKILLS_ROOT` set to `~/.config/superpowers/skills`
- Used consistently throughout all paths

## Bug Fixes

- Fixed duplicate upstream remote addition when forking
- Fixed find-skills double "skills/" prefix in output
- Removed obsolete setup-personal-superpowers call from session-start
- Fixed path references throughout hooks and commands

## Documentation

### README
- Updated for new skills repository architecture
- Prominent link to superpowers-skills repo
- Updated auto-update description
- Fixed skill names and references
- Updated Meta skills list

### Testing Documentation
- Added comprehensive testing checklist (`docs/TESTING-CHECKLIST.md`)
- Created local marketplace config for testing
- Documented manual testing scenarios

## Technical Details

### File Changes

**Added:**
- `lib/initialize-skills.sh` - Skills repo initialization and auto-update
- `docs/TESTING-CHECKLIST.md` - Manual testing scenarios
- `.claude-plugin/marketplace.json` - Local testing config

**Removed:**
- `skills/` directory (82 files) - Now in obra/superpowers-skills
- `scripts/` directory - Now in obra/superpowers-skills/skills/using-skills/
- `hooks/setup-personal-superpowers.sh` - Obsolete

**Modified:**
- `hooks/session-start.sh` - Use skills from ~/.config/superpowers/skills
- `commands/brainstorm.md` - Updated paths to SUPERPOWERS_SKILLS_ROOT
- `commands/write-plan.md` - Updated paths to SUPERPOWERS_SKILLS_ROOT
- `commands/execute-plan.md` - Updated paths to SUPERPOWERS_SKILLS_ROOT
- `README.md` - Complete rewrite for new architecture

### Commit History

This release includes:
- 20+ commits for skills repository separation
- PR #1: Amplifier-inspired problem-solving and research skills
- PR #2: Personal superpowers overlay system (later replaced)
- Multiple skill refinements and documentation improvements

## Upgrade Instructions

### Fresh Install

```bash
# In Claude Code
/plugin marketplace add obra/superpowers-marketplace
/plugin install superpowers@superpowers-marketplace
```

The plugin handles everything automatically.

### Upgrading from v1.x

1. **Backup your personal skills** (if you have any):
   ```bash
   cp -r ~/.config/superpowers/skills ~/superpowers-skills-backup
   ```

2. **Update the plugin:**
   ```bash
   /plugin update superpowers
   ```

3. **On next session start:**
   - Old installation will be backed up automatically
   - Fresh skills repo will be cloned
   - If you have GitHub CLI, you'll be offered the option to fork

4. **Migrate personal skills** (if you had any):
   - Create a branch in your local skills repo
   - Copy your personal skills from backup
   - Commit and push to your fork
   - Consider contributing back via PR

## What's Next

### For Users

- Explore the new problem-solving skills
- Try the branch-based workflow for skill improvements
- Contribute skills back to the community

### For Contributors

- Skills repository is now at https://github.com/obra/superpowers-skills
- Fork → Branch → PR workflow
- See skills/meta/writing-skills/SKILL.md for TDD approach to documentation

## Known Issues

None at this time.

## Credits

- Problem-solving skills inspired by Amplifier patterns
- Community contributions and feedback
- Extensive testing and iteration on skill effectiveness

---

**Full Changelog:** https://github.com/obra/superpowers/compare/dd013f6...main
**Skills Repository:** https://github.com/obra/superpowers-skills
**Issues:** https://github.com/obra/superpowers/issues
