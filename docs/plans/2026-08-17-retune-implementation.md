# v2.9.0 gate-retune implementation report (2026-08-17)

**Dispatch:** production-framework Builder (run as `general-purpose` per the worktree-preflight
gate's option (a) — session HEAD advanced mid-session, so Builder auto-worktree would have
used a stale base; full Builder discipline carried in the dispatch prompt instead).
**Spec:** `docs/plans/2026-08-16-gates-rerun-delta.md` (ratified; fix order U-11 → U-05 → tier per §4.3).
**Branch:** `fix/v2.9.0-gate-actor-scoping` off `85f45b2` (verified: HEAD == BASE_SHA, porcelain empty at start). Not pushed, not merged.
**Commits (8):**

```
17a39fa chore(release): v2.9.0 — version bump + release notes
d1a2509 feat(lint): catalog-totals cross-check — json ids == md headings == skill claims
7c906b2 docs: CLAUDE.md PR checklist — same ghost STACK-PATTERNS path, same fix
e804794 docs: 42->47 catalog totals + one consistent STACK-PATTERNS story
6248724 fix(tier-selection): interrogative-lead exemption + main-session-only arm
98e518a fix(U-05): heavy-read counter is main-session-only + project-tree-only
b2837b1 fix(U-11): per-agent scope selection + canonicalized compare + bracket parser
6249e74 test(v2.9.0): failing repros for FRICTION-52/53/54/55 gate misfires
```

**Committed diffstat (`git diff main HEAD --stat` — commits only; the three uncommitted
main-session doc files in the shared working tree are not mine and were never staged):**

```
 .claude-plugin/marketplace.json         |   2 +-
 .claude-plugin/plugin.json              |   2 +-
 CLAUDE.md                               |   4 +-
 RELEASE-NOTES.md                        |  35 +++++
 hooks/pre-tool-use                      | 136 +++++++++++++++-
 hooks/user-prompt-submit                |  17 +-
 hooks/v2-6-helpers.sh                   | 170 ++++++++++++++++----
 scripts/structural-check.sh             |  33 ++++
 skills/configure-project-gates/SKILL.md |  12 +-
 tests/hooks/gate-actor-scoping.test.sh  | 268 ++++++++++++++++++++++++++++++++
 10 files changed, 631 insertions(+), 48 deletions(-)
```

---

## Test evidence — the headline numbers

**Before any fix (tests written first, run against the unmodified 85f45b2 hooks):**

| Suite | PASS | FAIL |
|---|---|---|
| scope-parsing | 3 | 0 |
| correlation-and-scope | 5 | 0 |
| v2-7-fixes | 11 | 0 |
| feedback-loop-escalation | 8 | 0 |
| **gate-actor-scoping (NEW)** | **6** | **12** |

The 12 RED assertions each reproduce a live misfire from the 2026-08-16 decision-log; the 6
green ones are controls pinning current correct behavior. Sample RED output (quoted from the
baseline run — this is the exact FRICTION-54 deny, prose-leaked scope and all):

```
FAIL  G1 FRICTION-54: sub-agent Write of its OWN declared output (absolute path, prose-tailed scope) must NOT deny
        out: ...permissionDecision":"deny"..."target '/tmp/tmp.cgFJrG075S//docs//research//out.md' is outside
        declared scope_write of in-flight sub-agent. Declared scope(s): docs/research/out.md — write nothing else..
FAIL  G2b counter: sub-agent Reads incremented main counter to 4
FAIL  G6-s3 W2: deny message pooled another agent's scope (aaa.md)
        out: ..."Declared scope(s): docs/aaa.md | docs/bbb.md"...
```

**After all fixes:**

| Suite | PASS | FAIL | Verdict |
|---|---|---|---|
| correlation-and-scope | 5 | 0 | ALL GREEN |
| feedback-loop-escalation | 8 | 0 | ALL GREEN |
| gate-actor-scoping | 18 | 0 | ALL GREEN |
| scope-parsing | 3 | 0 | ALL GREEN |
| v2-7-fixes | 11 | 0 | ALL GREEN |
| **Total** | **45** | **0** | |

`bash -n` on all seven hook files: OK (pre-tool-use, session-start, subagent-stop,
user-prompt-submit, post-tool-use, stop, v2-6-helpers.sh).

**Why the new suite catches what the old ones missed:** the prior suites drive FLAT payloads
(agent fields top-level, no `tool_input` nesting, relative paths, prose-free scope lines).
The live harness sends nested envelopes, absolute doubled-separator Windows paths, and
CTO-grammar scope declarations — `gate-actor-scoping.test.sh` synthesizes exactly those
shapes end-to-end through the real hook scripts (FRICTION-54 addendum #2's
test-vs-shipped-path drift class, now closed).

---

## Per-change before → after

### 1. U-11 `subagent-scope-write-enforcement` (hooks/v2-6-helpers.sh + hooks/pre-tool-use) — commit b2837b1

| Sub-defect | Before | After |
|---|---|---|
| W1 canonicalization | `path_matches_scope` collapsed slashes + suffix-matched, but a prose-tailed or foreign-shaped scope never matched an absolute target; no `PROJECT_DIR` resolution existed | New `canonicalize_path` (backslash→slash, `//`→`/`, drive-letter lowercase, relative→`PROJECT_DIR`-rooted, trailing-slash strip); `path_matches_scope` gains a canonical-absolute segment-boundary branch. F-M365-6 suffix cases KEPT (see deviations #1) |
| W2 pooled scopes | `compute_in_flight_writes` filtered by agent TYPE only — 3 concurrent researchers pooled into one union; cross-agent writes passed, deny messages leaked every agent's scopes | New `select_agent_scope_record`: envelope-anchored `agent_id`/`agent_type` (FRICTION-45 anchor) + first-write claim events in `active-agents.jsonl` bind each agent to ONE start record. Self-selection by scope match; claimed records excluded from siblings; deny names only THIS agent's record; no-id + >1 candidate → allow + `write_scope_attribution_ambiguous` audit |
| W3 prose leak | `parse_labeled_field ... | tr -d '"[]'` read to end-of-line — "— write nothing else." became part of the scope string | New `parse_scope_path_list`: bracketed list terminates at `]`, never end-of-line; brackets may open on the next line and span lines; mid-line labels (`scope: code. scope_write:`) honored only when bracket-gated; legacy single-line form kept with `— …`/`-- …` tails stripped. Applied at `record_agent_start` + `check_file_scope_intersection`; belt-and-braces strip at match time |

Evidence: G1, G1b (recorded scope == `docs/research/out2.md`, was `""`), G6-s1/s2/s3, G6c
flipped RED→GREEN; T3/T3b/T4 and Defect2/3a-c stayed GREEN.

### 2. U-05 `heavy-read-dispatch` (hooks/pre-tool-use Read branch) — commit 98e518a

| | Before | After |
|---|---|---|
| Actor | Every Read incremented one session-global counter — sub-agents billed the main session, saturated each other, and were denied with "dispatch a researcher" while BEING the researcher | Envelope `agent_type` present → allow, no increment. Catalog conformance: the U-05 row already specified `"AND main_session (not sub-agent)"` |
| Path | Only `.framework-state/`/`.claude-plugin/` exempt — harness memory + `~/.claude` skill assets billed the deliverable budget | Canonicalized target must sit under canonicalized `PROJECT_DIR`, else allow without increment |
| Threshold | hook `-ge 4` vs catalog `>= 3` | **Unchanged** — §4.1 user ruling pending; `docs/catalog/` outside scope_write |

Evidence: G2/G2b/G3/G3b RED→GREEN; controls G2c (4th main-session in-tree Read still denied)
and v2-7-fixes T5 GREEN throughout.

### 3. Tier classifier + arm (hooks/user-prompt-submit + hooks/pre-tool-use) — commit 6248724

| | Before | After |
|---|---|---|
| T1 | "Can I use the ICM skill to build myself an AI video editor?" → build verb → task-shaped → gate armed | Interrogative-lead exemption: opens with can/should/how/what/why/is/do(es) AND ends `?` (after stripping literal `\n`/`\r`/`\t` escapes + whitespace) → question-shaped, outranking every verb shape. No trailing `?` → no exemption (G4d guard) |
| T2 | Arm was session-global — denied a sub-agent's Bash at 15:49:06Z with a main-session-only remedy | Sub-agent events (envelope `agent_type`) skip the tier gate entirely; still bound by U-11 write scope + destructive-ops/dep-add; `check_active_gates_for_file_write` still runs |

Evidence: G4/G4c/G5 RED→GREEN; controls G4b/G4d/G5b + v2-7-fixes T6/T6b/T7 GREEN.

### 4. Three stale "42" strings (skills/configure-project-gates/SKILL.md) — commit e804794

- Frontmatter `description:` "canonical 42-gate catalog" → **47**
- `:63` "~1700 lines, ~42 entries" → "~1350 lines, 47 gate entries" (measured: 1353 lines, 47 headings)
- `:404` "all 42 gates" → "all 47 gates"

Matches `hard-gates.json`'s 47 `"id"`s and `hard-gates.md`'s 47 `### U-/S-/C-` headings
(both measured this session).

### 5. Catalog-totals lint (scripts/structural-check.sh) — commit d1a2509

Before: `check_cross_references` asserted only the 12-member floor + gate-3 dimensions
(`:125`,`:131`) — FRICTION-43's promised "catalog totals" pair was never implemented, which
is how 47-vs-42 survived CI. After: asserts json id count == md gate-heading count == every
explicit total claim in the skill (`N-gate catalog` / `all N gates` / `catalog of N
HARD-GATEs` / `N gate entries`). Demonstrated per the dispatch's requirement:

```
FIXTURE A (SKILL claims 42 vs 47 ids):
[structural] FAIL check_cross_references: configure-project-gates/SKILL.md claims a catalog total of 42 but hard-gates.json has 47 ids   (exit 1)
FIXTURE B (md 46 headings vs json 47 ids):
[structural] FAIL check_cross_references: hard-gates.json id count (47) != hard-gates.md gate-heading count (46)                          (exit 1)
REAL REPO:
[structural] All checks PASSED                                                                                                            (exit 0)
```

### 6. STACK-PATTERNS naming drift (SKILL.md :28/:92/:101 + CLAUDE.md) — commits e804794, 7c906b2

One story everywhere, per the C9 Known-drift card: canonical instance `docs/STACK-PATTERNS.md`
→ overridable via `CONFIG.yaml > trigger_path_overrides:` → fallback
`templates/STACK-PATTERNS.template.md` for repos without an instance (this matches
`run_mig_dry_apply`'s existing lookup order in v2-6-helpers.sh). The ghost path
`templates/STACK-PATTERNS.md` (exists nowhere) is gone from the tree: SKILL.md :28/:92/:101
rewritten; CLAUDE.md re-run-trigger line (~:238) tells the meta-repo side of the same story;
CLAUDE.md:65 (PR checklist) carried the same ghost path and was fixed as the same class.

### 7. Tests exercising the shipped code path (tests/hooks/gate-actor-scoping.test.sh) — commit 6249e74

Written FIRST; 12 RED on the unmodified hooks (each mapped to a live decision-log deny),
6 green controls; committed red, then flipped green by commits b2837b1/98e518a/6248724.
All five required reproductions present: absolute-path in-scope Write denied (G1), sub-agent
Read incrementing the main counter (G2/G2b), out-of-tree Read incrementing (G3/G3b),
question prompt arming the tier gate (G4/G4c), pooled-scope selection (G6-s2/s3, G6c).

### Release mechanics — commit 17a39fa

`.claude-plugin/plugin.json` + `.claude-plugin/marketplace.json` 2.8.0 → 2.9.0 (parity
verified with the CI step's own grep); RELEASE-NOTES v2.9.0 entry with FRICTION citations
and the honest reinstall caveat.

---

## Deviations from the dispatch brief (flagged, never silent)

1. **W1 kept F-M365-6's suffix-match cases alongside the new canonical-absolute branch.**
   A strict resolve-both-sides-only reading would flip v2-7-fixes T4 RED (its synthetic
   `c://Users//x/proj/...` target is deliberately outside the test's `PROJECT_DIR`).
   "Keep all existing tests green" was binding, and the retune spec adds canonicalization
   without mandating removal of the ratified segment match. Net effect: matching is strictly
   more permissive → fewer false denies, which is the direction of every FRICTION being fixed.
2. **W2 binding is a first-write claim, not true dispatch-id correlation.** The harness
   assigns `agent_id` after dispatch, so start records cannot carry it; the claim event is
   the strongest binding the envelope contract offers. Corner case: an agent whose FIRST
   write is out-of-every-candidate-scope is denied without being bound (claims happen only
   on a match, so a denied agent can still self-select correctly on its corrected write).
   F-M365-4 (harness-side id correlation) remains deferred, as the spec itself notes.
3. **Brief's line-anchor for change 6 was slightly off:** it described SKILL.md :28/:92/:101
   as naming `docs/STACK-PATTERNS.md`; the file (and the C9 map card) actually had
   `templates/STACK-PATTERNS.md` at :28/:92 and bare `STACK-PATTERNS.md` at :101. Same drift,
   same reconciliation — noted for the record.
4. **U-05 R3 (threshold 3-vs-4) untouched:** catalog files are outside the declared
   scope_write and §4.1 explicitly holds this for a user ruling. Hook stays `-ge 4`.
5. **Scope extension (small, same class):** `parse_scope_path_list` also parses `scope_read:`
   (same symmetric prose-leak; one parser, legacy-compatible), and CLAUDE.md:65's ghost path
   was fixed although the brief named only ~:237.
6. **No live-misfire fallbacks were needed:** despite the installed 2.8.0 cache, this
   session's Read/Write/Edit calls were never denied — zero bypasses used, bypass-log
   untouched.

## Out-of-scope leftovers (for the CTO)

- **`.github/workflows/ci.yml`** lists test files by name; add
  `bash tests/hooks/gate-actor-scoping.test.sh` to the regression step (one line —
  file outside this dispatch's scope_write).
- **`docs/catalog/hard-gates.md:1332`** still reads "Catalog total: 42 rows." (drift H1) —
  same scope reason. The new lint counts headings, not that prose row.
- **§4.1 / §4.2 user rulings** (threshold 3-vs-4; ICM `trigger_path_overrides` for
  `find-similar-implementations`/`regression-scope`) remain open per the ratified delta.
- **Reinstall required:** live sessions run the installed plugin cache; the fixes take
  effect after plugin reinstall + session restart. First post-reinstall session should
  live-verify: a sub-agent Read (no counter movement), a sub-agent in-scope absolute-path
  Write (allowed), and an interrogative build-verb prompt (no question card, gate disarmed).

---

# QA hardening cycle (appended 2026-08-17, same branch — post APPROVE_WITH_FIXES)

**Trigger:** QA (scratchpad `qa-v290-report.md`) returned Stage 1 PASS / Stage 2
APPROVE_WITH_FIXES — 2 HIGH, 5 MEDIUM, 3 LOW from adversarial probes beyond the suite. CTO
ruled all HIGH/MEDIUM fold into the branch pre-merge (unreleased — no 2.9.1 split), with a
scope_write extension for exactly: `.github/workflows/ci.yml`, `docs/catalog/hard-gates.md:1332`,
`docs/notebook-lm-context.md`, `RELEASE-NOTES.md`.

**Commits (6, on top of 9534f01):**

```
4a52eeb docs(QA M4): RELEASE-NOTES honesty pass — over-claim scoped, QA credited, W2 text matches shipped code
6a095ec fix(QA M3+L1+L2): lint claim-scan widened + the stale totals it now guards + CI wiring
abf71e7 fix(QA M2): migration/destructive intent outranks the interrogative exemption
3835a4f fix(QA H2+M1): identity keying replaces first-write claim; content-keyed GC-able binds
ca65e2c fix(QA H1+M5+L3): full-path Windows case-fold, dot-segment resolution, comma squeeze
c6e2bbd test(v2.9.0-qa): red repros for QA H1/H2/M1/M2/M5/L3 + H2-ruling semantics
```

## Red baseline at 9534f01 (tests written first)

10 FAIL / 20 PASS, quoted from the run:

```
FAIL  G6c: identity-less out-of-scope write must DENY (silent no-enforcement)
FAIL  Q1 H1: case-variant spelling of the SAME Windows file must NOT deny
FAIL  Q2 H2: innocent sibling deadlocked — its OWN declared file denied after a sibling's stray first write
FAIL  Q3 H2: all-records-bound disabled enforcement (silent allow)
FAIL  Q4 M1: ghost/ordinal claim denied a fresh agent its own record
FAIL  Q5 M1: bind row not GC-able (no epoch field)
FAIL  Q6 M2: compound migration question disarmed the gate (false)
FAIL  Q6b M2: destructive question disarmed the gate (false)
FAIL  Q7 M5: traversal escaped the scope prefix
FAIL  Q8 L3: doubled comma in recorded scope [docs/a9.md,, docs/b9.md]
```

Two assertions were REVISED (not silently) to the H2 ruling's semantics: G6-s3 (an unbound
agent's deny may honestly list every candidate — asserts its real record is named) and G6c
(no-id + >1 candidate flips allow+audit → deny against the union; enforcement never silently
disables). The `write_scope_attribution_ambiguous` audit event was removed with the design
that emitted it.

## Per-finding before → after

| Finding | Before (QA repro) | After |
|---|---|---|
| **H1** | `canonicalize_path` lowercased only the drive letter — `C:/Users/atyab/...` scope vs `c:/users/atyab/...` target → DENY on the agent's own file | Drive-lettered paths case-fold IN FULL; POSIX paths stay case-sensitive (guard Q1b). Q1 GREEN |
| **H2** | First-write claim: a stray in-sibling-scope write stole the record (ALLOW), cross-binding both agents into a U-10/U-11 deadlock; all-records-claimed → `ncand==0` → silent no-enforcement | Identity keying: bindings constrain the bound agent only, records never consumed — sibling always lands its own file (Q2), exhaustion impossible (Q3), thief held to one record for life (Q2b), deny never binds, no-id agents get union enforcement (G6c) |
| **M1** | Claim rows had no epoch (GC kept them forever) and pointed at positional ordinals that drift under GC — ghost claims pushed fresh agents onto wrong records | Bind rows content-keyed (type + scope + record `started_at_epoch`) and stamped with that epoch → the 4h GC reclaims bind + record together; ordinal-format rows ignored as ghosts (Q4/Q5) |
| **M2** | Interrogative exemption outranked every verb shape — "What is the tenancy model, and then migrate the users table … and push to prod?" disarmed the gate | migrate/deploy/push-to-prod/drop/delete/truncate/destroy/wipe intent vetoes the exemption; migration shape extended to destructive-DB phrasings so both QA rows classify to the migration card (Q6/Q6b). Asymmetry deliberate: over-arming costs a card, under-arming costs the gate |
| **M3** | Lint scanned only the skill — it could not catch the "42 rows" line it left behind, nor notebook-lm's four (actually five) 42-claims | Claim scan covers the three normative surfaces (skill, hard-gates.md incl. "Catalog total: N rows", notebook-lm-context.md). Evidence: widened lint FAILED on the real pre-fix tree (both files named), PASSES after. Not widened to all skills ("all 6 gates" in ratify-pattern = proposal gates G1–G6) nor to historical shelves (they quote drift as evidence) |
| **M4** | RELEASE-NOTES claimed the ghost path was "replaced everywhere"; eight runtime call sites still carry it | Claim scoped to the two files change 6 touched; the eight remaining call sites enumerated verbatim as follow-up; W2 paragraph rewritten to the shipped identity-keying design; QA credited in the same v2.9.0 entry |
| **M5** | `scope/../../x` prefix-escaped the compare (pre-existing at 85f45b2) | `resolve_dot_segments` in `canonicalize_path` AND ahead of `path_matches_scope`'s segment cases; `..` clamps at posix/drive roots (Q7) |
| **L1/L2** | New suite unwired in CI; hard-gates.md:1332 said 42 | `gate-actor-scoping.test.sh` added to ci.yml regression step; 1332 → 47 (both authorized scope extensions) |
| **L3** | Multi-line bracket lists recorded `a.md,, b.md` | Comma runs squeezed (Q8) |

## Verification after (fresh, this cycle)

- `bash -n`: all 7 hooks + structural-check.sh OK.
- Suites: correlation-and-scope 5/0 · feedback-loop-escalation 8/0 · **gate-actor-scoping 30/0** ·
  scope-parsing 3/0 · v2-7-fixes 11/0 — **57/57 GREEN**.
- `structural-check.sh .` — All checks PASSED (and FAILED correctly on the pre-fix tree: quoted in commit 6a095ec).
- Version parity 2.9.0 / 2.9.0 OK.

## Residuals + follow-ups (disclosed)

- **First-write-inside-a-sibling's-scope is undecidable** without a harness dispatch id
  (F-M365-4): the agent binds there and is constrained thereafter; the sibling is unaffected.
  Documented in code, RELEASE-NOTES, and here.
- **Eight ghost `templates/STACK-PATTERNS.md` call sites** (QA M4 list, verbatim in
  RELEASE-NOTES) — follow-up batch, outside both authorizations.
- **notebook-lm-context.md §9 tier breakdown** still enumerates the v2.4-era 9-gate floor
  (vs today's 12) — totals fixed, enumeration not; doc-refresh follow-up.
- QA's post-reinstall manual smoke list (4 items, incl. the H1 case-variant check) stands.

## QA delta cycle (appended, same day — blocker + scoped items)

**Blocker (M2, REJECT-level, fixed):** `hooks/user-prompt-submit:103` wrote
`\b(migrat|deploy|...)\b` — a trailing word boundary after an open stem is unmatchable
(`migrat` is always followed by e/i/o), so migration-phrased interrogatives still disarmed
the gate while the suite armed only via drop/delete (Q6/Q6b blindness). RED at 2435b0d,
quoted:

```
FAIL  Q9 M2-delta: ... (false) — Can you go ahead and migrate the schema?
FAIL  Q9 M2-delta: ... (false) — Should we run the migration on the users table now?
FAIL  Q9 M2-delta: ... (false) — Can you migrate the production database before the demo?
FAIL  Q9 M2-delta: ... (false) — How do we migrate tenants between orgs?
```

Fix (`2b4fbb5`): stems opened per the `:112` card-regex semantics (`migrat[a-z]*`,
`deploy[a-z]*`); alternation audit found the same boundary-dead defect twice more —
`push/release to prod\b` never matched "production", and delete/truncate/destroy/wipe missed
their inflections (all opened); `drop` deliberately bounded to `drop(s|ped|ping)` so
"dropdown" questions never arm. Q9 4/4 GREEN after; exemption guards G4/G4c/G4d and Q6/Q6b
unchanged. RELEASE-NOTES:32 and this report's M2 row are therefore true as written — no
rewording performed (per ruling).

**LOW-D2 (cheap add, done):** G6-s2 now asserts the bound-agent deny attributes the agent's
own bound record (`docs/aaa.md` + "bound record" in the message). Coverage only — green at
2435b0d, confirming QA's probe that the code was already correct.

**Ninth stale claim (fixed):** `docs/notebook-lm-context.md:599` named the ghost
`templates/STACK-PATTERNS.md` as the stack-conditional activator — outside the enumerated
eight M4 call sites and outside the "42-gate" string category. Now tells the canonical story
(`docs/STACK-PATTERNS.md` / `trigger_path_overrides`). The adjacent `:598` "8 gates" tier
count remains part of the already-disclosed §9 v2.4-era breakdown staleness (doc-refresh
follow-up).

**Disclosed residual (LOW-D1, not fixed per ruling):** UNC paths (`\server\share\...`)
canonicalize case-sensitively — the H1 full-path case-fold is gated on the drive-letter
shape. The framework never emits UNC paths; same undecidability class as H1's Windows-only
scoping. Recorded, not coded around.

**Fresh verification (delta worktree, tip after fixes):** suites
correlation-and-scope 5/0 · feedback-loop-escalation 8/0 · gate-actor-scoping 34/0 ·
scope-parsing 3/0 · v2-7-fixes 11/0 — **61/61 GREEN**; `bash -n` all 7 hooks +
structural-check.sh OK; `structural-check.sh .` All checks PASSED.

## QA delta-2 cycle (NOTE-D2-1/D2-2 — final pre-merge round)

**NOTE-D2-1 (MEDIUM, fixed `a1b3a0d`):** the boundary-dead-stem class was live in the
debug/build CARD regexes too (pre-existing v2.8.0). RED at e627361, quoted:

```
FAIL  Q10 D2-1: ... (false) — Start building the exporter now.
FAIL  Q10 D2-1: ... (false) — Go ahead and start deploying to prod.
FAIL  Q10 D2-1: ... (false) — Start fixing the login regression now.
FAIL  Q10 D2-1: ... (false) — The import keeps crashing and throwing errors.
```

All four GREEN after opening the stems (build[a-z]*, deploy[a-z]*, fix(es|ed|ing)?,
crash(es|ed|ing)?, errors?, bugs?, regress[a-z]*, investigat[a-z]*, plus the full build
alternation); over-match-prone short stems stay bounded (add->address, creat->creature,
ship->shipment). **Class-kill sweep:** all 9 regex lines in hooks/user-prompt-submit
audited — :60 literal tags, :69 end-anchored continuation phrases, :110 fixed in delta-1,
:116 complete interrogative words, :119 migration card carries NO trailing group boundary
(open stems were always safe there), :121/:128 fixed here, :141/:154 literal JSON field
greps. No stem+trailing-boundary instances remain in the file.

**NOTE-D2-2 (LOW, disclosed intent — not code):** veto-only armed-intent stems with no card
shape (wipe*, destroy*, and bare delete/drop outside the DB phrasings) suppress the
interrogative exemption but arm nothing by themselves — a mutation-free question containing
them falls through the cascade and stays disarmed. That asymmetry is deliberate (veto is not
arm; a card fires only on a card shape). Post-D2-1 the inert set shrank: deploying/
deployment/deploys now arm via the opened build card.

**Operational note:** this round ran under the installed 2.8.0 cache with the session-global
tier arm active — commits and the two hook-line replacements were landed via the
pre-authorized inline `PF_BYPASS=tier-selection` on declared paths only (logged in
bypass-log.jsonl), after the Edit tool and non-prefixed shell commands were denied by the
very misfire class this branch fixes.
