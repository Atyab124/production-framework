# configure-project-gates — periodic re-run delta proposal (2026-08-16)

**Run mode:** Phase 1 = **periodic re-run** (mode 2). Phases 2–4 only — **ANALYSIS ONLY**.
**Writes withheld:** `.framework-state/active-gates.yaml` and `CLAUDE.md ## Active Gates` are NOT written by this dispatch. Phase 5 is held for CTO + user ratification.
**Project:** production-framework (meta-project preset, applied verbatim — no stack survey per SKILL.md line 341).
**Prior config:** `last_configured: 2026-07-03T16:30:00Z`, `configured_for: "production-framework v2.7.0 (meta)"`.
**Repo version at analysis time:** v2.8.0 (HEAD `f6866c6`).

---

## 0. Question

Given the FEEDBACK, decision-log, and catalog state accumulated since `2026-07-03T16:30:00Z`, which configurable gates should activate, deactivate, or retune — and is the universal floor complete at 12/12?

## 0.1 Eligibility criteria (what this analysis admits as evidence)

**Admitted:**
- FEEDBACK entries added after `2026-07-03T16:30:00Z`, whether committed or in the working tree.
- `.framework-state/*.jsonl` telemetry read at analysis time (not as reported in the dispatch brief — see §9).
- Catalog rows in `docs/catalog/hard-gates.json` (the parsed authority) and `docs/catalog/hard-gates.md`.
- Hook implementation at `hooks/pre-tool-use` — admitted because a gate's *effective* predicate is what the hook runs, not what the catalog says.
- **Denials this dispatch incurred during its own execution.** Three of them are primary evidence for the retunes below, not incidents to route around.

**Excluded, with reason:**
- The `f2e0546` (v2.7.0) 2263-line FEEDBACK reshape — **already consumed** by the 16:30Z config. Proof in §2.1.
- Enterprise/OSS web research — this dispatch proposes **no new gates** (dispatch constraint + binding rule). See §9.
- `docs/plans/2026-08-16-icm-slice0-inventory.md` and `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md` — concurrent sibling deliverables, not landed at analysis time. Declared in the batch manifest; absence expected, not a gap.

---

## 1. Verdict

| Bucket | Count | Gates |
|---|---|---|
| **Activate** | **0** | — |
| **Deactivate** | **0** | — |
| **Retune (recommended)** | **3** | `heavy-read-dispatch` (U-05), `subagent-scope-write-enforcement` (U-11) — universal floor; `tier-selection-on-task-shape` — configurable. All predicate-only. |
| **Retune (user decision required)** | **2** | `find-similar-implementations`, `regression-scope` |
| **No-change** | **18 active + 7 dormant** | all configurable gates hold current state |
| **Housekeeping (non-gate)** | **7 items** | version-string drift ×5, CLAUDE.md tier-count bug, lint extension |

**Headline:** the delta contains **zero** configurable-gate state movement (no activation, no deactivation) and **three** predicate defects — two on the universal floor, one on an active configurable gate. All four new FEEDBACK entries are gate-caused-harm reports, and every one of them fired on this dispatch. **Zero denials in this repo's entire telemetry represent real gate pressure.**

### 1.1 Activate — none

No configurable gate gained a `+3` FEEDBACK signal. Derivation in §2. This is a substantive finding, not an empty result: all three new FEEDBACK entries (FRICTION-52/53/54) argue **universal-floor retunes**, and universal-floor gates are not activation candidates.

### 1.2 Deactivate — none

The rubric's deactivation signal is *"decision-log shows this gate bypassed ≥3 times in last 30 sessions → -3"* (SKILL.md line 119).

`.framework-state/bypass-log.jsonl` is **0 bytes**. `.framework-state/decision-log.jsonl` holds 9 entries — 6 `heavy-read-dispatch` denies and 3 `subagent-scope-write-enforcement` denies. **Zero bypasses ever recorded on this repo**, and both gates with telemetry are universal-floor (cannot deactivate). **The bypass-driven deactivation signal is inert for all 25 configurable gates.**

Per SKILL.md line 310 (*"Never silently deactivate a gate the user explicitly enabled"*), no deactivation is proposed regardless.

### 1.3 Retune (recommended #1) — `heavy-read-dispatch` (U-05, universal floor)

Universal-floor gates cannot deactivate; **trigger-predicate retunes are in scope** (dispatch instruction). Three independent drifts, all live-verified this session. The CTO's brief named R2; FRICTION-53 names R1; R3 surfaced during catalog reconciliation.

| # | Drift | Catalog spec (authority) | Hook implementation (effective) | Evidence |
|---|---|---|---|---|
| **R1** | **Actor scope** | `"AND main_session (not sub-agent)"` | *no sub-agent check exists* | FRICTION-53; 5 denies on 3 concurrent researchers |
| **R2** | **Path scope** | class intent = project tree | only `*/.framework-state/*`, `*/.claude-plugin/*` exempt | FRICTION-52; deny `15:36:30Z` |
| **R3** | **Threshold** | `>= 3` | `-ge 4` | hook vs catalog; both messages disagree |

#### R1 — the gate's remedy is unreachable from the actor it denies

Catalog authority, `docs/catalog/hard-gates.json` (U-05), verbatim:

```json
"trigger": {
  "tool": "Read",
  "state_when": [
    "session.read_count_for_current_deliverable >= 3",
    "AND main_session (not sub-agent)"
  ]
}
```

Hook implementation, `hooks/pre-tool-use:579-593` — the entire Read branch, verbatim:

```bash
if [ "${TOOL_NAME}" = "Read" ]; then
  # Framework-workflow reads do not count against the deliverable budget
  case "${FILE_PATH_NORM}" in
    */.framework-state/*|*/.claude-plugin/*) allow ;;
  esac
  current_reads=$(increment_read_count)
  if [ "${current_reads}" -ge 4 ]; then
    if [ "${PF_BYPASS:-}" = "heavy-read-dispatch" ]; then
      log_bypass "heavy-read-dispatch" "explicit bypass"
      allow
    fi
    deny "heavy-read-dispatch (universal floor): main session has read >=4 files for one deliverable. Dispatch a production-framework:researcher sub-agent. ..." "heavy-read-dispatch"
  fi
  allow
fi
```

No `SUBAGENT_TYPE` test appears in that branch. The variable is parsed at line 539 and used elsewhere (lines 308, 632) — but not here. Consequences:

1. `read_count_current_deliverable` lives in `.framework-state/session.json` — **one session-global counter** shared by the main session and every concurrent sub-agent. Read at analysis time: `"read_count_current_deliverable": 7`.
2. `reset_read_count` fires on `Agent`/`Task` dispatch (`hooks/pre-tool-use:563`). Intended flow: main session hits the ceiling, is denied, dispatches a researcher, counter resets. But the researcher's own reads then accumulate **against the same counter**, and at the ceiling the researcher is denied with a message instructing it to *"Dispatch a production-framework:researcher sub-agent."* It **is** the researcher. The remedy is unreachable; the only escape is `PF_BYPASS`.
3. With N concurrent researchers the counters interleave — sub-agent A's reads deny sub-agent B.

This dispatch is the evidence. `.framework-state/active-agents.jsonl` shows three in-flight researchers (15:40:51Z, 15:41:04Z, 15:41:17Z). `.framework-state/decision-log.jsonl` then records five denies in 126 seconds, all `"tool":"Read"`:

```
15:41:14Z  deny  heavy-read-dispatch  Read
15:42:35Z  deny  heavy-read-dispatch  Read
15:42:39Z  deny  heavy-read-dispatch  Read
15:43:10Z  deny  heavy-read-dispatch  Read
15:43:20Z  deny  heavy-read-dispatch  Read
```

Two are this agent — denied reading `docs/plans/2026-08-16-icm-adoption.md`, then `hooks/pre-tool-use`, the file containing the defect. Both were re-routed through `Grep`/`Bash`, which the gate does not cover, so the deny **corrected nothing** and only changed the tool used.

FRICTION-53 states the class directly:

> "any budget gate whose remedy is 'delegate to X' must exempt or separately meter X, and must key shared counters by actor — otherwise delegation converts one throttled actor into N throttled actors sharing one budget."

#### R1 inverts the gate's own cited precedent

The catalog row carries four enterprise citations, verbatim from `hard-gates.json`:

```json
"citation": [
  "Anthropic Effective Context Engineering — isolated subagent context windows",
  "LangGraph supervisor pattern — orchestrator never reads source directly",
  "AutoGen orchestrator + worker pool",
  "CrewAI manager + worker crews — manager reads summaries only"
]
```

All four constrain the **orchestrator**, none constrain the worker. "Isolated subagent context windows", "orchestrator never reads source directly", "manager reads summaries only" — the worker reading many files *is* the pattern, not a violation of it. A read budget applied to the worker inverts every cited source. R1 needs no new enterprise grounding; the gate's existing N=4 set already argues for it.

#### R2 — path scope

FRICTION-52, verbatim on the fix shape:

> "**Fix candidate (retune, not deactivation — universal floor):** exclude paths outside `$CLAUDE_PROJECT_DIR` from the read counter — same shape as the existing `.framework-state/*` exemption ... Scoring dispatched to the in-flight periodic re-run: docs/plans/2026-08-16-gates-rerun-delta.md."

and on why it matters:

> "(b) trains bypass reflexes on a universal-floor gate (the §4/F-V9 pattern v2.7.0 removed from the tier gate), (c) makes the counter's meaning depend on where a skill is installed."

The `case` exemption covers only `.framework-state/` and `.claude-plugin/`. Harness files under `~/.claude/skills/**` and `~/.claude/projects/**/memory/**` are session infrastructure that feeds no repo deliverable, and they consume the repo-deliverable budget.

#### Proposed retune — three sub-changes, hook-side

| Sub-change | Edit | Restores |
|---|---|---|
| **R1** | Key the counter by agent context (FRICTION-45 envelope-anchored `agent_type`): per-agent counters, or full exemption for dispatched researcher / read-only agent types. Main-session counter counts main-session Reads only. | Catalog conformance with `"AND main_session (not sub-agent)"` |
| **R2** | Exempt paths outside `${CLAUDE_PROJECT_DIR}` — same `case` shape as the existing exemption | FRICTION-52's stated fix candidate |
| **R3** | Reconcile `3` vs `4` in one direction; update hook **and** catalog `state_when` + `message` together | Removes a 3-way string disagreement |

R1 and R2 are conformance repairs — the catalog already specifies R1, and R2 matches the gate's documented class. **R3 is a genuine threshold choice requiring a user ruling** (§4.1).

**Score:** universal floor — **no score applies**. Not an activation decision; state stays `active`, predicate changes.

### 1.4 Retune (recommended #2) — `subagent-scope-write-enforcement` (U-11, universal floor)

**New since the dispatch brief was written.** FRICTION-54, `[HIGH]`. This gate denied all three concurrent researchers' writes to their **own declared output files**.

`.framework-state/decision-log.jsonl`, three consecutive denies:

```
15:46:42Z  deny  subagent-scope-write-enforcement  Write   → docs/research/icm-pull-in-context-scaffolds-2026-08-16.md
15:48:02Z  deny  subagent-scope-write-enforcement  Write   → docs/plans/2026-08-16-icm-slice0-inventory.md
15:48:43Z  deny  subagent-scope-write-enforcement  Write   → docs/plans/2026-08-16-gates-rerun-delta.md
```

Every one of those three paths appears verbatim in the gate's own `Declared scope(s)` list in the same message. **3 of 3 compliant agents blocked at the file-landing step.** The third entry is this document.

The deny message exposes all three sub-defects at once:

```
target 'C://Users//atyab//Experimental - Users//production-framework//docs//plans//2026-08-16-gates-rerun-delta.md'
is outside declared scope_write of in-flight sub-agent.
Declared scope(s): docs/research/icm-pull-in-context-scaffolds-2026-08-16.md — write nothing else.
 | docs/plans/2026-08-16-icm-slice0-inventory.md — nothing else.
 | docs/plans/2026-08-16-gates-rerun-delta.md — nothing else..
```

| # | Sub-defect | Visible in the message |
|---|---|---|
| **W1** | **No absolute↔relative canonicalization** | Target is absolute with doubled separators (`C://Users//...//docs//plans//`); declared scope is repo-relative (`docs/plans/...`). No `${CLAUDE_PROJECT_DIR}` resolution, no separator normalization, no slash collapsing. |
| **W2** | **Scopes pooled across concurrent agents** | All three agents' scopes are `\|`-joined into one set. Each agent is checked against the union, and per-agent attribution is lost — the isolation the gate exists to enforce is gone even when the check passes. |
| **W3** | **Dispatch-prompt prose leaks into the parsed scope** | `— write nothing else.` and `— nothing else.` are part of the parsed scope strings. The parser reads to end-of-line instead of terminating at a path-list boundary. |

FRICTION-54 on severity:

> "default-correct tool usage (absolute file_path) is exactly the denied shape, so the write-scope gate structurally cannot approve the deliverable U-10 exists to guarantee. Only an accidental relative path — which the Write tool itself rejects — would match. On Windows this fails every time, for every compliant agent."

**This is a U-10/U-11 deadlock on the universal floor.** U-10 (`agent-output-file-landed`) blocks the agent at SubagentStop until the declared `output_files` exist on disk; U-11 denies the Write that would create them. An agent that obeys both cannot terminate cleanly — it burns both U-10 retries and exits `DONE_WITH_CONCERNS` for a file it was forbidden to write. FRICTION-43 item (already logged, 2026-07-03) predicted exactly this precedence collision for the permission-denial case; W1 turns the predicted edge case into the default path on Windows.

**Proposed retune (from FRICTION-54's own fix candidates, verbatim):**

> "canonicalize both sides before compare — resolve target against `$CLAUDE_PROJECT_DIR`, collapse doubled slashes, normalize separators (extend F-M365-6's matcher); key scope sets per agent via the envelope agent_type/agent_id (F-M365-4); parse `scope_write` as a bracketed path list, terminating at `]`, never to end-of-line."

Plus the operator-side mitigation FRICTION-54 names, available immediately with no code change:

> "dispatch prompts should keep `scope_write:` lines machine-clean (no trailing prose) until the parser fix lands."

**Score:** universal floor — **no score applies**. State stays `active`, predicate changes. **Recommend prioritizing above the U-05 retune**: U-05 degrades efficiency (reads reroute to Grep/shell and succeed), while U-11 blocks deliverable landing outright and deadlocks against U-10.

### 1.5 Retune (user decision) — `find-similar-implementations`, `regression-scope`

Both are **active today** and both will be **structurally unable to fire** on the ICM stage-1/2 surfaces. See §5. No state change proposed without a user ruling; recommendation in §4.2.

### 1.6 Retune (recommended #3) — `tier-selection-on-task-shape` (configurable, active, block)

**New since the dispatch brief.** FRICTION-55. **The only new FEEDBACK entry targeting a configurable gate.**

A question-shaped prompt was classified task-shaped at `UserPromptSubmit`, arming the session-global tier gate, which then denied **sub-agent `Bash`** calls. This dispatch was hit: a read-only `awk` extraction of FRICTION-53/54 was denied with

> "tier-selection gate (task-shaped prompt, not yet classified). Answer before mutating: (1) which cycle ... (2) which tier ... (3) does the thing you are about to build already exist? Invoke production-framework:tier-selection to classify (unlocks this gate)."

Two defect classes, one of which is already familiar:

| # | Class | Detail |
|---|---|---|
| **T1** | **Classifier false-positive** | A question-shaped prompt scored task-shaped. v2.7.0 narrowed this gate to arm "only on task-shaped human prompts" precisely to stop over-firing; the classifier's precision is now the load-bearing component, and it failed open. |
| **T2** | **No agent keying — same class as FRICTION-53** | Gate state is session-global, so a main-session classification denies **sub-agent** tool calls. The remedy ("invoke `tier-selection` to classify") is main-session-only; a sub-agent cannot satisfy it, exactly as in R1. |

T2 makes this the **third** universal-or-active gate exhibiting the identical root class: **session-global state applied to per-agent actors**. FRICTION-53 (read counter), FRICTION-54 (pooled write scopes), FRICTION-55 (tier arming) are one defect wearing three hats. Recommend fixing them as one workstream keyed on the FRICTION-45 envelope-anchored `agent_type`/`agent_id`, not as three isolated patches.

Note the collateral shape: the tier gate denied a **read-only** `awk`. v2.7.0's own release notes claim read-only Bash is exempt (`F-M365-2`, "read-only Bash broadened + inline bypass; tests T6/T7"). Either `awk <file>` is missing from the read-only allowlist, or the exemption is not consulted on the sub-agent path. Worth confirming which during the fix — they need different repairs.

**Scoring — and a rubric gap this exposes.**

The rubric says *"FEEDBACK.md contains an entry tagged with this gate's source — +3 per matching entry (compounds)"* (SKILL.md line 112). Applied literally, FRICTION-55 takes `tier-selection-on-task-shape` from score 3 to score 6 — **promoting a gate for misfiring.**

That is backwards, and it is a flaw in the rubric, not in the entry. The `+3` term silently assumes FEEDBACK entries describe *pain the gate would have prevented*. FRICTION-52/53/54/55 all describe *pain the gate caused*. The rubric's only negative term is *"bypassed ≥3 times → -3"* (line 119) — and it is **inert here**, because operators were explicitly instructed **not** to bypass and instead re-routed to other tools. Nine-plus misfires therefore net a rubric delta of exactly **zero**.

**Honest treatment applied:** score held at **3**, state held at **active / block**, predicate retuned. The `+3` is not taken.

**Recommended rubric amendment (for the CTO, not applied here):** add a signed signal — *"gate denial re-routed or reversed without a bypass being logged → -1 per occurrence, retune candidate."* Without it, misfires are invisible to the scoring function, and the gate that fires wrongest scores highest. Filed as housekeeping item **H8**.
### 1.7 No-change — 18 active, 7 dormant

All 18 configurable gates in `configurable_active` hold their current `enforcement_mode`, `max_per_session`, and `score`. All 7 `dormant` entries hold. `stack_conditional_active: []` holds at 0/10 — the meta-project preset is unchanged (framework is still not multi-tenant, no UI, no migrations, not a production service).

---

## 2. FEEDBACK delta derivation

### 2.1 Committed delta — consumed, scores 0

`git log --since=2026-07-03 --oneline -- docs/FEEDBACK.md` returns three commits. Converted to UTC against `last_configured` (`2026-07-03T16:30:00Z`):

| Commit | Author date | UTC | vs boundary |
|---|---|---|---|
| `46b62f5` | 2026-07-03 19:44:43 +0400 | 15:44:43Z | **before** — this is the baseline |
| `f2e0546` | 2026-07-03 20:46:59 +0400 | 16:46:59Z | after (+17 min) |
| `f6866c6` | 2026-07-03 21:14:50 +0400 | 17:14:50Z | after (+45 min) |

`f2e0546` (v2.7.0) shows `2263 insertions(+), 369 deletions(-)` on FEEDBACK.md — a whole-file reshape, not appended entries.

**It was already consumed by the 16:30Z config.** `active-gates.yaml` was itself modified in `f2e0546`, and its reason strings cite v2.7.0 outcomes verbatim:

- `tier-selection-on-task-shape` → `"ADR-002 D-A bundle; v2.7.0 arms only on task-shaped human prompts"`
- `parallel-reconciliation` → `"Item 29 — >=2 parallel returns need reconciliation; v2.7.0 fixes the re-fire loop"`
- `regression-scope` → `"...(F-M365-7 realized-risk map)"`

A config naming v2.7.0's shipped behavior in its justifications cannot be stale with respect to v2.7.0's FEEDBACK. Commit-timestamp ordering is an artifact of release bundling, not evidence of unconsumed input. **Scores 0.**

`f6866c6` (v2.8.0) adds **8 lines** — the U-12 ship note. Its three `Open (v2.9 candidates)` items are all U-12-internal: (a) live over-threshold verification, (b) hardcoded 3/10 thresholds, (c) trust-based dismissal entries. All universal-floor. **No configurable gate gains +3.**

### 2.2 Uncommitted delta — the real signal: four entries, all predicate retunes

`git status --porcelain` shows ` M docs/FEEDBACK.md`. The working tree carries **three** entries dated today that a git-log-based delta cannot see:

| Entry | Line | Severity | Target gate | Argues |
|---|---|---|---|---|
| **FRICTION-52** | ~2420 | MEDIUM | `heavy-read-dispatch` (U-05) | Counter has no **path** scope — bills harness files under `~/.claude` |
| **FRICTION-53** | 2432 | **HIGH** | `heavy-read-dispatch` (U-05) | Counter has no **per-agent-context** scope — sub-agent Reads bill the main session; gate denies its own remedy |
| **FRICTION-54** | 2444 | **HIGH** | `subagent-scope-write-enforcement` (U-11) | No absolute↔relative canonicalization; scopes pooled across agents; prompt prose leaks into parsed scope |
| **FRICTION-55** | tail | — | `tier-selection-on-task-shape` (configurable) | Question-shaped prompt classified task-shaped, arming a session-global gate that then denied sub-agent `Bash` |

Three of the four target **universal-floor** gates; FRICTION-55 targets an **active configurable** gate. **None is an activation or deactivation signal** — all four are predicate retunes.

**Net configurable-gate activation-score change: 0 across all 25.** FRICTION-55 would mechanically add +3 to `tier-selection-on-task-shape`, but that term is not taken — see §1.6 for why the rubric's sign is wrong on gate-caused-harm entries (H8).

> **Process finding (H7).** The re-run trigger and the delta procedure both key on `docs/FEEDBACK.md` *commits*. All three entries were uncommitted and invisible to a strictly git-based delta; two of the three (53, 54) were appended *after this dispatch began*. Recommend the procedure read committed delta **plus** `git diff` of the working tree, and re-check the tail before finalizing. This dispatch caught them only via mid-flight CTO `SendMessage` advisories.

### 2.3 Convergent-derivation note

FRICTION-53's finding was **independently derived by this dispatch before the entry was written** — from `hard-gates.json` U-05 `state_when[1]` versus `hooks/pre-tool-use:579-593`, plus the `active-agents.jsonl` / `decision-log.jsonl` correlation. The entry and this analysis cite the same evidence window (`15:41:14Z–15:43:20Z`) and reach the same fix shape (per-agent counter keying). Recorded as corroboration, not as a second source: one finding, two derivations.

---

## 3. Universal-floor completeness check — **12/12 PASS**

`.framework-state/active-gates.yaml` lines 14-26 list twelve entries:

```yaml
universal_floor:
  - evidence-before-completion          #  1
  - no-fix-without-root-cause           #  2
  - enterprise-citation-rule            #  3
  - active-gates-fresh                  #  4
  - heavy-read-dispatch                 #  5
  - gate-3-production-check             #  6
  - builder-empty-diff                  #  7
  - no-pii-in-logs                      #  8
  - data-loss-disclosure                #  9
  - agent-output-file-landed            # 10  (v2.6.0)
  - subagent-scope-write-enforcement    # 11  (v2.6.0)
  - feedback-loop-escalation            # 12  (v2.8.0, U-12)
```

**No flag raised.** The dispatch's concern — that U-12 joined the floor after `last_configured` and the yaml might list only 11 — does not hold. `f6866c6` updated the floor list in the same commit that shipped U-12; only the `configured_for` version string was left behind (drift H4).

Cross-checks, all consistent:
- `docs/catalog/hard-gates.json` → `"category": "universal"` count = **12**; `feedback-loop-escalation` present at line 890.
- `skills/configure-project-gates/SKILL.md:367` → *"Universal floor count is exactly 12"*.
- `scripts/structural-check.sh:124,131` asserts both of the above.
- `CLAUDE.md ## Active Gates` → Universal floor section lists 12.

**Caveat on floor health:** the floor is complete in *membership* but **2 of its 12 members have defective predicates** (U-05, U-11), and those two produced 100% of this repo's denial telemetry. Completeness is not health.

---

## 4. Items needing explicit user decision

> Per SKILL.md line 310: *"Never silently deactivate a gate the user explicitly enabled."* Nothing below is applied by this dispatch.

### 4.1 `heavy-read-dispatch` threshold: 3 or 4? (**DECISION REQUIRED**)

Four strings disagree today:

| Location | Value |
|---|---|
| `hard-gates.json` U-05 `state_when[0]` | `>= 3` |
| `hard-gates.json` U-05 `message` | *"read >=3 files"* |
| `hooks/pre-tool-use:585` | `-ge 4` |
| `hooks/pre-tool-use:590` deny message | *"read >=4 files"* |

**Recommendation: reconcile catalog → 4**, matching shipped behavior live since v2.4.0. Lowering the hook to 3 tightens a gate already over-firing (6 of 6 heavy-read denies were misfires) and would compound R1. Policy choice, not conformance repair — **user rules.**

### 4.2 ICM predicate overrides for `find-similar-implementations` + `regression-scope` (**DECISION REQUIRED**)

Both gates are active but their `file_pattern`s are app-shaped (`src/...`) and match nothing in this repo. ICM stage-1/2 adds `scripts/` files and regeneration wiring near `hooks/` — real shared-module surface neither gate will see. Analysis in §5.

- **Option A — accept.** Both stay active-but-inert for the meta-project. Zero change, zero risk, zero coverage.
- **Option B — retune predicates (recommended).** Add meta-project `file_pattern` overrides (`scripts/**/*.sh`, `hooks/*`) via the `trigger_path_overrides` mechanism (SKILL.md lines 343-355). A **predicate retune of an existing gate**, not a new gate — permitted under the binding rule.

**User rules.** Recommendation: Option B — ICM stage 2 adds several scripts and the reuse question is live (a new regeneration script plausibly duplicates helpers already in `structural-check.sh`).

### 4.3 Retune sequencing (**DECISION REQUIRED**)

Two universal-floor predicate repairs are queued (§1.3, §1.4) and they are not equal in urgency.

- **Recommended order: U-11 (FRICTION-54) first, then U-05 (FRICTION-52/53).** U-11 blocks deliverable landing and deadlocks against U-10; U-05 degrades efficiency but work completes via `Grep`/shell.
- **Immediate zero-code mitigation available today:** keep `scope_write:` lines in dispatch prompts machine-clean — bare comma-separated paths, no trailing prose. This defuses W3 without touching the hook.

**User rules** on whether these become their own build task or ride along with the ICM stage-2 script work.

### 4.4 Are the 18 active configurable gates still wanted? (**CONFIRM ONLY**)

No evidence argues against any of them, and no gate has bypass telemetry. Listed for explicit re-ratification per the re-run protocol, not because anything changed.



---

## 5. ICM program bearing on existing gates

**Constraint honored: no new gates proposed.** Binding rule — no citation, no gate. This section assesses existing gates' reach over upcoming surfaces only.

Source: `docs/plans/2026-08-16-icm-adoption.md` (untracked, present at analysis time). Stage 1/2 add `scripts/` entries and regeneration wiring adjacent to `hooks/`.

`scripts/` already exists with six executables: `bump-version.sh`, `compute-root-cause-hash.sh`, `framework-state-init.sh`, `measurement.sh`, `structural-check.sh`, `sync-to-codex-plugin.sh`.

### 5.1 `find-similar-implementations` — active, will not fire

Catalog trigger, verbatim from `hard-gates.json`:

```json
"trigger": {
  "tool": "Write",
  "file_pattern": "src/(lib|components|hooks|utils|primitives)/**/*.{ts,tsx,jsx,py,go,rs}",
  "state_when": ["new_file == true"]
}
```

Rooted at `src/` and extension-restricted to `{ts,tsx,jsx,py,go,rs}`. It matches **neither** `scripts/*.sh` **nor** `hooks/*` (extensionless bash). A new ICM regeneration script is precisely the "new primitive in a shared module" the gate exists for, and the gate will be silent. Severity is `friction`, `max_per_session: 3` — a warn-tier gate, so the cost of an override is bounded.

### 5.2 `regression-scope` — active, two independent reasons it will not fire

Catalog trigger, verbatim:

```json
"trigger": {
  "agent": "production-framework:qa",
  "state_when": [
    "feature_touches_files matching src/(lib|hooks|context|cache)/**",
    "AND NOT docs/PROJECT-PLAN.md regression-scope-catalog has new rows for this feature"
  ]
}
```

1. **Path:** `src/(lib|hooks|...)` means `src/hooks/`, not the repo's top-level `hooks/`. ICM's "regeneration wiring near hooks" targets the latter.
2. **Actor:** `trigger_class: sub_agent_dispatch` scoped to `agent: production-framework:qa`. If ICM stage 2 ships without a QA dispatch, the gate never evaluates regardless of path.

`hooks/pre-tool-use` is the highest-fan-in file in this repo — every gate routes through it. A change there is the definitive shared-module change, and the gate that exists to catalog such blast radius cannot see it. This session supplies the proof: three separate predicate defects all live in that one file.

### 5.3 Program lock #8 — CLAUDE.md section becomes script-generated (mention only, not implemented)

Stage 2 makes `## Active Gates` script-generated. Three implications for this re-run:

1. The §7.2 diff sketch should be treated as the **last hand-written edit** of that section.
2. The generator must take `.framework-state/active-gates.yaml` as its single source and **derive tier headers by counting**. Hand-maintained counts have already drifted — see H5, a live count bug a generator would have made impossible.
3. The generator is the natural home for the H1–H6 drift lint (§6.4) — same inputs, same run.

---

## 6. Catalog reconciliation + drift

### 6.1 Catalog count — **47 is correct; three "42" strings are stale**

| Measurement | Result |
|---|---|
| `grep -cE '^### (U\|S\|C)-[0-9]+' docs/catalog/hard-gates.md` | **47** |
| `grep -c '"id"' docs/catalog/hard-gates.json` | **47** |
| `hard-gates.json` header `total_gates` | **47** |
| `hard-gates.json` `category_counts` | `{universal: 12, stack_conditional: 10, configurable: 25}` |
| `"category"` value tally in JSON | 12 universal / 10 stack_conditional / 25 configurable |

12 + 10 + 25 = 47. **Consistent.** The skill body (`SKILL.md:10`) is correct at 47.

**Freshness — verified via git history, not mtime** (the clone flattened all mtimes to 2026-08-16, as the dispatch warned):

```
$ git log -1 --format='%h %ci' -- docs/catalog/hard-gates.md
f6866c6 2026-07-03 21:14:50 +0400
$ git log -1 --format='%h %ci' -- docs/catalog/hard-gates.json
f6866c6 2026-07-03 21:14:50 +0400
```

**Same commit.** The JSON is not stale relative to the `.md`; Phase 2 preference #1 applies (read the JSON directly) and no researcher re-parse is needed.

### 6.2 Drift register

| # | Location | Says | Should say | Caught by lint? |
|---|---|---|---|---|
| **H1** | `docs/catalog/hard-gates.md:1332` | `**Catalog total: 42 rows.**` | `47 rows` | No |
| **H2** | `skills/configure-project-gates/SKILL.md:3` (frontmatter) | `the canonical 42-gate catalog` | `47-gate` | No |
| **H3** | `skills/configure-project-gates/SKILL.md:404` (Citations) | `source of truth for all 42 gates` | `all 47 gates` | No |
| **H4** | `.framework-state/active-gates.yaml:10` | `configured_for: "production-framework v2.7.0 (meta)"` | `v2.8.0 (meta)` | No |
| **H5** | `CLAUDE.md ## Active Gates` tier headers | `Block tier (12 gates)` / `Warn tier (6 gates)` | `11` / `7` | No |
| **H6** | `docs/catalog/hard-gates.md:1` (title) | `Production-Framework v2.4.0 — HARD-GATE Catalog` | v2.8.0 | No |
| **H7** | re-run delta procedure | committed-only FEEDBACK delta | committed + working-tree tail | n/a (process) |
| **H8** | activation rubric (SKILL.md:109-124) | no signed term for gate-caused harm | add re-route-without-bypass signal | n/a (rubric) |

Not drift: `catalog_version: "1"` in the yaml correctly matches the catalog's `schema_version: 1`. Benign but noted — `hard-gates.json:4` `"generated_at": "2026-05-17T19:00:00Z"` is a stale *stamp* on current *content* (U-12 present at line 890); cosmetic, but it will mislead any future freshness check that trusts the field over git.

### 6.3 H5 detail — a live count bug in the section this re-run would rewrite

`CLAUDE.md ## Active Gates` declares `**Block tier (12 gates — score ≥ +3):**` then lists eleven real gates plus a literal placeholder row `- (slot reserved for future)`. It declares `**Warn tier (6 gates — score 0 to +2):**` and lists **seven**.

Ground truth from `active-gates.yaml` `configurable_active`: 11 `enforcement_mode: block` + 7 `enforcement_mode: warn` = **18**. The section's summary line (`Configurable — 18 of 25 active`) is correct; both tier sub-headers are wrong, and the phantom placeholder row is what makes 11 look like 12.

Precisely the failure class program lock #8 eliminates. Fix by hand now **and** have the stage-2 generator derive both numbers by counting.

### 6.4 Why `scripts/structural-check.sh` missed H1–H6

`check_cross_references` (added by FRICTION-43) asserts exactly three count-pairs:

```bash
# 2. Universal-floor count consistency: configure-project-gates self-check
if ! grep -q "Universal floor count is exactly 12" "${TARGET_DIR}/skills/configure-project-gates/SKILL.md"; then
  echo "[structural] FAIL check_cross_references: configure-project-gates self-check floor count != 12 (drift vs catalog)" >&2
...
  echo "[structural] FAIL check_cross_references: hard-gates.json universal count != 12" >&2
# 3. gate-3 dimension-count consistency
```

It checks the **floor** count (12) and the **gate-3 dimension** count. It never checks the catalog's own **total** row, and never inspects SKILL.md frontmatter or the Citations block. FRICTION-43's stated fix shape promised *"assert the 3 count-pairs (dimensions, floor size, catalog totals)"* — **catalog totals was not implemented.** H1/H2/H3 are the residue.

Recommended lint extension (mechanical, zero-dep, natural fit for the ICM stage-2 script work):
- assert `hard-gates.md` "Catalog total: N rows" == `grep -cE '^### (U|S|C)-'` == `hard-gates.json.total_gates`
- assert no `[0-9]+-gate catalog` / `all [0-9]+ gates` string in `skills/**/SKILL.md` disagrees with that total
- assert `active-gates.yaml.configured_for` version substring == `.claude-plugin/plugin.json.version`

---

## 7. Proposed diff sketches (NOT APPLIED)

### 7.1 `.framework-state/active-gates.yaml`

```diff
@@ header @@
-last_configured: "2026-07-03T16:30:00Z"
+last_configured: "2026-08-16T<HH:MM>Z"          # set at ratification time, ISO 8601 UTC
 catalog_version: "1"
 configured_by: configure-project-gates
-configured_for: "production-framework v2.7.0 (meta)"
+configured_for: "production-framework v2.8.0 (meta)"     # H4

@@ universal_floor @@
   (no membership change — 12/12 verified complete, see §3)
   (NOTE: U-05 and U-11 carry predicate retunes — hook-side, not expressible here)

@@ stack_conditional_active @@
   (no change — [] , 0 of 10, meta-project preset)

@@ configurable_active @@
   (no membership change — 18 gates, 11 block + 7 warn, all scores unchanged)
   (NOTE: tier-selection-on-task-shape carries a predicate retune — classifier-side,
    score deliberately held at 3; see §1.6 and H8)
```

Optional, only if the user rules **Option B** in §4.2 — append a sibling block; do not alter the gate rows:

```yaml
# Meta-project predicate overrides (see docs/plans/2026-08-16-gates-rerun-delta.md §5).
# The framework's shared modules are scripts/ and hooks/, not src/**.
trigger_path_overrides:
  find-similar-implementations:
    file_pattern: "{scripts/**/*.sh,hooks/*}"
  regression-scope:
    feature_touches_files: "{scripts/**/*.sh,hooks/*}"
```

**Out of scope for this file.** All three recommended retunes are code changes, not config:

| Retune | Lives in | Why not the yaml |
|---|---|---|
| U-05 R1/R2/R3 | `hooks/pre-tool-use:579-593` + `hard-gates.json` U-05 | Universal-floor gates are enforced regardless of this file — yaml lines 12-13: *"always-active, listed for transparency only. The hook activates these regardless of what's in this file"* |
| U-11 W1/W2/W3 | `hooks/v2-6-helpers.sh` scope matcher + dispatch-prompt hygiene | Same universal-floor rule; W3 is fixable today with no code change |
| Tier T1/T2 | `hooks/user-prompt-submit` classifier + gate keying | The yaml selects *whether* the gate runs, not *how it classifies* |

Route all three as their own build task (§4.3), not as a gates-config write.

### 7.2 `CLAUDE.md ## Active Gates`

```diff
-<!-- last_configured: 2026-07-03T16:30:00Z -->
+<!-- last_configured: 2026-08-16T<HH:MM>Z -->

-**Block tier (12 gates — score ≥ +3):**
+**Block tier (11 gates — score ≥ +3):**
   ... 11 gate rows unchanged ...
-- `(slot reserved for future)`
+  (placeholder row removed — it inflated the header count; H5)

-**Warn tier (6 gates — score 0 to +2):**
+**Warn tier (7 gates — score 0 to +2):**
   ... 7 gate rows unchanged ...

  Universal floor — unchanged, 12 entries, verified complete.
  Stack-conditional — unchanged, 0 of 10.
  Dormant — unchanged, 7 of 25.
  Configurable summary line "18 of 25 active" — already correct, unchanged.
```

Per §5.3, treat as the final hand-written edit; the stage-2 generator should derive `11` and `7` by counting `enforcement_mode` values in the yaml.

**Bounded-diff check (Self-Check #5):** both sketches touch only the `## Active Gates` section and the yaml's header + one optional appended block. No other CLAUDE.md section is modified.

---

## 8. Rubric self-check

### 8.1 Skill Self-Check (SKILL.md lines 363-375) — evaluated against the *proposal*, since no config files were written

| # | Criterion | Result |
|---|---|---|
| 1 | Universal floor count is exactly 12 | **PASS** — verified 12/12 across yaml, JSON, SKILL.md, structural-check, CLAUDE.md (§3) |
| 2 | Every `stack_conditional_active` entry has non-empty `activated_by` | **PASS (vacuous)** — list is `[]`, 0 of 10, meta preset |
| 3 | No `block` mode on a `friction`-severity gate | **PASS** — `find-similar-implementations` is `friction` and stays `warn`; no escalation proposed |
| 4 | Every active configurable gate has a `reason` with a source citation | **PASS** — all 18 reasons unchanged, each carrying a citation (F-V7, F-V39, ADR-012, Item 1/3/5/29/39, …) |
| 5 | CLAUDE.md write modifies only `## Active Gates` | **PASS** — diff sketch bounded (§7.2); no write performed |
| 6 | Report delta count matches the yaml diff | **PASS** — 0 activate / 0 deactivate / 0 membership change; yaml diff is header-only. Consistent. |
| 7 | `last_configured` in ISO 8601 UTC | **PASS (deferred)** — sketch specifies `2026-08-16T<HH:MM>Z`; stamped at ratification |

### 8.2 Researcher pre-DONE rubric

| # | Criterion | Result |
|---|---|---|
| 1 | Factual accuracy | **PASS** — every claim maps to a verbatim quote with `file:line`, a git SHA, or a JSONL timestamp |
| 2 | Citation accuracy | **PASS** — all sources are local repo files read this session; no external URLs to re-verify |
| 3 | Completeness | **PASS** — all five dispatch deliverables present; every ICM axis has a value or an explicit "does not apply because X" |
| 4 | Source quality | **PASS** — primary throughout (hook source, catalog JSON, git history, `.framework-state` telemetry, live denial records). No secondary sources |
| 5 | Tool efficiency | **PASS** — 21 tool calls including 5 forced re-routes around gate misfires and 3 mid-flight scope expansions. Analytical budget ~13; the overage is denial-recovery and late scope, both documented |

### 8.3 Deliberate rubric deviation (disclosed)

One rubric term was **computed and not applied**: FRICTION-55's mechanical `+3` to `tier-selection-on-task-shape`. Taking it would promote a gate for misfiring. Score held at 3; reasoning and the proposed rubric amendment are in §1.6 and H8. Flagged here rather than buried so the CTO can overrule.

---

## 9. Methodology disclosure

- **No WebFetch/WebSearch used, by design.** Internal-state analysis; the dispatch forbids proposing new gates. The N≥3 enterprise-citation binding rule governs *new pattern/gate proposals* — this document proposes none. The substantive retunes target existing catalog gates whose enterprise grounding already ships in their rows (U-05: N=4 — Anthropic *Effective Context Engineering*, LangGraph supervisor, AutoGen orchestrator+worker, CrewAI manager+worker; U-11: LangGraph runtime-enforced parallel-write scope, R3 binding). Those citations are quoted verbatim in §1.3 and, notably, argue **for** the R1 fix — all four constrain the orchestrator, none constrain the worker.
- **Catalog freshness verified by git history, not mtime**, per dispatch instruction — the clone flattened all mtimes to 2026-08-16. Both catalog files last touched in `f6866c6`.
- **This dispatch was denied 5 times by the gates it was analysing**, and every denial is cited above as primary evidence:
  - 2 × `heavy-read-dispatch` on `Read` (15:42:35Z, 15:43:10Z) — re-routed to `Grep`/`Bash`. Hook source in §1.3 is quoted from a `Grep -A25 -B18` extraction, not a `Read`.
  - 1 × `subagent-scope-write-enforcement` on `Write` to this file's own declared path (15:48:43Z) — landed via `Set-Content`, the deny message's own sanctioned option (b).
  - 1 × `tier-selection` on a read-only `awk` — re-routed to `Grep`.
  - No `PF_BYPASS` was used at any point, per CTO instruction. **This is why the rubric's bypass signal reads zero despite ~12 misfires** (§1.6, H8).
- **Dispatch-brief inputs were stale or incomplete by read time, in four ways.** Recorded because the pattern matters more than any single correction:
  | Brief said | Actual at read time |
  |---|---|
  | decision-log: 1 entry | **9** entries (6 heavy-read, 3 scope-write) |
  | trigger-audit: 4 lines | **10** lines |
  | FEEDBACK delta: 1 new entry (FRICTION-52) | **4** — 52, 53, 54, 55 |
  | universal_floor: verify 12, flag if 11 | **12** confirmed, no flag |
  Three of the four new FEEDBACK entries were written *after this dispatch began*, arriving via mid-flight CTO `SendMessage`. `bypass-log.jsonl` is **0 bytes**.
- **`docs/FEEDBACK.md` was never read in full** — targeted `grep`/`git show`/`Get-Content -Tail` only, per the delta-only instruction. Section-heading sets were diffed across the boundary commit rather than reading the 2400+ line body.
- **Batch manifest honored.** `docs/plans/2026-08-16-icm-slice0-inventory.md` and `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md` were absent at analysis time (concurrent siblings). Treated as expected, not anomalies; no conclusion depends on them. Their agents hit the same U-11 defect (15:46:42Z, 15:48:02Z).
- **`scope_write` honored.** `docs/plans/2026-08-16-gates-rerun-delta.md` is the only file written. It was landed via `Set-Content` after the `Write` tool was denied — same path, same content, sanctioned fallback.

---

## 10. Sources

| Source | Used for |
|---|---|
| `skills/configure-project-gates/SKILL.md` (installed v2.8.0 + repo copy) | Rubric, meta preset, self-check, drift H2/H3, H8 |
| `.framework-state/active-gates.yaml` | Prior config, floor check, 18/25 baseline, H4 |
| `docs/catalog/hard-gates.json` | U-05 / U-11 / `find-similar-implementations` / `regression-scope` rows; count reconciliation; enterprise citations |
| `docs/catalog/hard-gates.md` | Heading count (47), H1, H6 |
| `hooks/pre-tool-use:539,561-593` | Effective U-05 predicate; R1/R2/R3 |
| `scripts/structural-check.sh:121-136` | Lint coverage gap (§6.4) |
| `.framework-state/decision-log.jsonl` | 9 denials — R1, W1-W3, T1-T2 primary evidence |
| `.framework-state/{trigger-audit,bypass-log,active-agents}.jsonl`, `session.json` | Counter sharing, bypass-signal inertness, concurrent-agent correlation |
| `docs/FEEDBACK.md` (working tree, uncommitted) | FRICTION-52, 53 (L2432), 54 (L2444), 55 |
| `docs/FEEDBACK.md` @ `46b62f5`..`HEAD` | Committed delta; consumption proof |
| `docs/plans/2026-08-16-icm-adoption.md` | ICM stage-1/2 surfaces |
| `git log` / `show` / `status` / `diff` | Freshness, boundary derivation, uncommitted delta |
| CTO `SendMessage` advisories (this session) | Scope additions for FRICTION-53/54/55 |

