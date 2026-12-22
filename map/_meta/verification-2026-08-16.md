# Re-verify pass — slice 5, 2026-08-16

**Scope.** Adversarial re-verification of the landed map: 11 full cluster cards, 4 stub-only
shelf contracts, 13 process cards + the verb shelf contract, the census, the change-impact
index, and the four entry/hub files. Method authority: `icm-architect/references/system-map.md`
§5 — *"After the first fill, rip the load-bearing claims again (especially Hits / Does not hit).
Wrong waterfalls are more expensive than missing cards."*

**Posture.** Every claim below was attacked, not confirmed: the attempt was to make the card
*wrong* against the subject tree via `grep`/`sed` line reads and `git log`. A claim is HELD only
because refutation failed. Subject-tree defects found on the way are **recorded on cards, never
corrected in the subject** — this map does not edit what it maps.

---

## 1. Claims sampled — 28 load-bearing, refute-attempt outcome

Prioritised on `Hits` / `Does not hit` waterfalls and anything a change-planner would act on.

| # | Card | Claim attacked | How | Outcome |
|---|---|---|---|---|
| 1 | C1 | `CLAUDE.md` 238 lines; `:21` BINDING, `:167` Active Gates, `:232` bypass, `:237` re-run | line reads + `git show` | **REFUTED vs commit** — holds on disk, off-by-4 at `f6866c6` -> F-1 |
| 2 | C1 *DNH* | Editing `## Active Gates` prose changes nothing; `pre-tool-use:34` reads the yaml, never `CLAUDE.md` | read `:34` | HELD |
| 3 | C2 | 4 ports still `5.0.7`; all last touched `8ee47f0` (2026-04-30) | version greps + `git log -1` | HELD (exact) |
| 4 | C2 *DNH* | Bump does not hit the ports in practice; CI compares 2 of 6 declared files | `.version-bump.json` + `ci.yml:40-45` | HELD |
| 5 | C3 *Hits* | A `production-framework:<name>` ref with no folder fails the cross-ref lint | `structural-check.sh:98`,`:117` | HELD |
| 6 | C3 *DNH* | Editing a skill does not touch the same-named gate | catalog + hook read | HELD |
| 7 | C5 | `model:` at line 5 of all 12 agents; 6 opus / 6 sonnet; 4.8 KB–24.9 KB | per-file `sed -n 5p` + sizes | HELD (exact) |
| 8 | C5 *DNH* | `output_files:`/`scope_write:` are per-dispatch, not per-agent-file | `v2-6-helpers.sh:52`, `pre-tool-use:381` | HELD |
| 9 | C6 | `pre-tool-use` 787 lines; full check order `:575 :590 :610 :630 :640 :673 :717 :781 :785` | 29 line reads | HELD (all) |
| 10 | C6 *Hits* | Any hook edit hits `bash -n` on 7 files + 4 suites (`ci.yml:22-35`) | read `ci.yml` | HELD |
| 11 | C6 *DNH* | Nothing checks hook/catalog agreement beyond the 12-count lint at `:125` | read `:125`,`:131` | HELD |
| 12 | C7 | 47 ids counted in `hard-gates.json`; `:5` `total_gates:47`; SKILL `:10`=47, `:3`/`:404`=42 | `grep -c '"id"'` = 47 | **INCOMPLETE** — third stale 42 at `:63` -> F-7 |
| 13 | C7 *DNH* | Fixing the "42" hits no test and no runtime path | lint body read | HELD |
| 14 | C8 | `.gitignore:13-14` ignore+negate; `:10-12` the why | full file read | HELD (exact) |
| 15 | C8 | 12 state files; `expected-outputs`/`pending-reconciliation` 0 B; 7369/72/3/2 B | `ls -la` | HELD (exact) |
| 16 | C9 | `CONFIG.template.yaml` `file_paths` read back at `structural-check.sh:85` | read `:60-92` | **REFUTED** — actual `:65-72` -> F-2 |
| 17 | C9 *drift* | Skill names `templates/STACK-PATTERNS.md` at `:28`, `:92`, `:101` | `grep -n` | **REFUTED** — `:101` is a bare mention -> F-3 |
| 18 | C10 | 189 lines; 3 scripts fork-frozen, 3 moved; 1 CI-wired | `git log -1` per script | HELD (exact) |
| 19 | C10 *Hits* | New `tests/hooks/` file is not picked up — `ci.yml:32-35` names 4 suites, no glob | read `ci.yml` | HELD |
| 20 | C11 | `tests/` 52 files / 8 dirs; 48 fork-frozen across 7 dirs | `find` counts | HELD (exact) |
| 21 | C12 | `docs/FEEDBACK.md` 2470 lines | `wc -l` = 2472 | **REFUTED** -> F-4 |
| 22 | C12 *Why* | Thresholds 3 bypasses / 10 denies; mtime is the window key | `stop:91`,`:92`,`:93`,`:114-116` | HELD |
| 23 | C13 | Manifest 541 lines; `:7 :13 :20 :54 :240 :307 :315 :473 :519`; 11 referencing files | line reads + `grep -rln` | HELD (exact, 11/11) |
| 24 | C4 | All 14 SP twins are `leftover` | `git log -1` per skill folder | **REFUTED** — 4 are post-fork live -> F-10 |
| 25 | v01–v07 | Every numbered step's `path:line` (hooks + cto/cycle/tier skills) | ~120 line reads | HELD (all) |
| 26 | v08–v13 | Every numbered step's `path:line` (FEEDBACK, gates skill, bump, CI, sync, patterns) | ~70 line reads | HELD (all) |
| 27 | v05 *census note* | `mig-dry-apply-pending.jsonl` correctly absent from the census | `ls .framework-state/` | HELD |
| 28 | effects | Rows point at cards that still say what the row claims (`v05` Gate A/B, `v11` CHECKS, `C7` lint) | follow 3 rows | HELD |

**Score: 28 sampled · 22 held · 6 refuted or incomplete.** Four further defects surfaced from the
whole-map audit (F-5, F-6, F-8, F-9) and the two ratified debts (F-10, F-11) — twelve fixes total.

---

## 2. Fixes applied — before -> after

| # | File | Before | After |
|---|---|---|---|
| F-1 | `map/CONTEXT.md` | `verified_against: f6866c6` undefined; citations silently resolve against the working tree | New **"What `verified_against: f6866c6` means here"** block: working tree at `f6866c6` with 4 files dirty; `CLAUDE.md` is 238 on disk / 234 at the commit. Recorded once, not on 24 cards |
| F-2 | `map/objects/templates-and-onboarding/CONTEXT.md` (x3: Shape, Hits, Surfaces) | "Read back by `scripts/structural-check.sh:85` (`CONFIG.yaml file_paths.project_plan`)" | "`scripts/structural-check.sh:65-72`" + Hits reworded to "Renaming the `file_paths.project_plan` key…greps that exact key out of a **project-root** `CONFIG.yaml`" (`:85` is the not-found FAIL echo) |
| F-3 | same card, *Known drift* | "…at `:28`, and again at `:92`, `:101`" | "…at `:28`, and again at `:92` — those two lines only; `:101` names a bare `STACK-PATTERNS`, not the `templates/` path" |
| F-4 | `map/objects/feedback-flywheel/CONTEXT.md` | "`docs/FEEDBACK.md` — 2470 lines" | "— 2472 lines" (now agrees with v08, which was already right) |
| F-5 | `map/CLAUDE.md` | 69 lines — 9 over the 60-line entry bound | 60 lines exactly; prose compressed, all 15 cluster rows + both routing sections intact |
| F-6 | `map/CLAUDE.md` | "…14 Superpowers twins, and **nine** more" (4 named + 9 = 13, but the hub resolves 14) | "…and **ten** more" |
| F-7 | `map/CONTEXT.md` C-1 row **and** `map/objects/gates/CONTEXT.md` *Why* | Both list two stale "42"s (`:3`, `:404`) | Both now say **three** (`:3`, `:63`, `:404`), with "fixing two of the three leaves C-1 alive". C7 also records that `:63` calls `hard-gates.md` "~1700 lines" against an actual 1353 |
| F-8 | `map/objects/_index.md` | `shelf:evals/regression (8)`; `shelf:evals/verification-root-cause (4)` | `(9)` and `(5)` — the shelf-count convention is files, and both undercounted `README.md` |
| F-9 | `map/objects/CONTEXT.md` | "C13 is stub-only for its other **63** documents" | "**64**" — agrees with the C13 card (65 on shelf, 1 carded) |
| F-10 | `map/objects/skills-sp-inherited/CONTEXT.md` + `map/objects/CONTEXT.md` | Both called all 14 twins `leftover`; the 4-live finding was buried as an "unresolved caveat" | **Split universe — 10 leftover, 4 live**, promoted to the top of the card on the v12 frontmatter precedent, with the four named and re-verified by `git log -1`: `dispatching-parallel-agents`, `writing-plans`, `writing-skills` (`f2e0546`), `finishing-a-development-branch` (`cc3dc2d`). Census was already correct |
| F-11 | `map/CONTEXT.md` | "The two questions this map answers"; the *what else moves* row said the index "arrives in slice 4" (landed) | "The **three** questions"; new ***How does X run?*** row routing to `processes/CONTEXT.md`; the stale forward reference replaced with a live link to `effects/CONTEXT.md` |
| F-12 | `map/objects/CONTEXT.md` | "## What is here now (slice 1) — Only this contract and `_index.md`" / "## What arrives in slice 2" | "## What is here" — present tense, describing the 15 landed cluster folders |

---

## 3. Drifts recorded, not corrected

The subject tree is the source of truth. These are defects **in the subject**, now carried on
cards so a change-planner meets them before editing.

- **D-1 — a third stale "42".** `skills/configure-project-gates/SKILL.md:63` reads
  "`docs/catalog/hard-gates.md` (~1700 lines, ~42 entries)". Both numbers are wrong: the file is
  **1353** lines and the catalog holds **47** ids. Two prior surfaces (`:3`, `:404`) were already
  recorded; this is the third and it was missed. Now on the C7 card and in collision C-1.
- **D-2 — the STACK-PATTERNS trigger path.** Root `CLAUDE.md:237` arms re-run trigger 4 on
  `templates/STACK-PATTERNS.template.md`; the skill performing the re-run watches
  `templates/STACK-PATTERNS.md` (`:28`, `:92`), which does not exist — `templates/` holds five
  files and none is that one. Pre-existing on the C9 card; re-confirmed, citation tightened.
- **D-3 — the stamp is a working tree, not a commit.** Four subject files were dirty when the map
  was written: `CLAUDE.md` (238/234), `docs/FEEDBACK.md` (2472/2418), `docs/cycle-state.md`
  (22/27), `.framework-state/active-gates.yaml` (185/173). All map citations resolve on disk and
  **not** against `git show f6866c6:<path>`. Recorded in `map/CONTEXT.md` (F-1).
- **D-4 — a universe value outside the closed set.** `_meta/schema.md` closes `universe` to
  `live | leftover | ghost`, but `processes/v13` frontmatter and four census rows carry
  `ghost-here / live-downstream`. The category is real and named in `map/CONTEXT.md`; the schema
  has not been widened to admit it. **Left as observed** — widening a closed set is a schema
  change, proposed and approved before use, never decided inside a re-verify pass.
- **D-5 — v08 steps 1-2 carry no `path:line`.** Correct rather than defective: they are the
  authoring half of a disclosed half-verb, owned by a user-level skill outside this repo. 105 of
  107 process steps carry a line citation; these are the two, and the card says why.

---

## 4. Walk tests 1-6 — executed cold

| # | Test | Result | Evidence |
|---|---|---|---|
| 1 | Subject entry file -> map one hop away | **PASS** | Root `CLAUDE.md:17` carries the routing row to `map/CLAUDE.md` **and** `map/effects/CONTEXT.md` |
| 2 | `map/CLAUDE.md` states colliding names without opening a card | **PASS** | Catalog names the four costliest (47-vs-42, no `cto.md`, skill-name = gate-id, SP twins) and routes to the hub's 14-row table. Full resolution is one hop to `CONTEXT.md`, which is the hub, not a card |
| 3 | One object card cites source, states the why, gives a first-order waterfall | **PASS** | All 11 full cards + the manifest card carry `## Why this shape` + `**Hits:**` + `**Does not hit:**` + `## See` (12/12). The 5 stub-only shelf contracts carry none — correct by design, they are contracts, not cards |
| 4 | From `effects/`, name what a change hits and what it does not | **PASS** | Cold probe "I am changing `hooks/v2-6-helpers.sh`" -> row 32 -> `[C6]` + `[v03][v04][v05]` + "editing Gate B leaves Gate A untouched" -> v05 *Does not hit* names Gate A at `v2-6-helpers.sh:168`, one hop, no restatement |
| 5 | Follow a `See` link — lands on source, not another essay | **PASS** | Every `Source:`/`As-built:` target across all 29 cards resolves to a real path; no card carries more than one `As-built:` |
| 6 | Token check: entry + hub + one card in the 2k-8k band | **PASS** | 4,042-4,476 tokens across four probes (heaviest = C6, the largest card). Entry 1,169 · hub 1,758 · largest card 1,548 |

**Supporting mechanical audit:** 148 relative links checked, **0 broken**; 29 reference-style link
definitions in `effects/` all resolve; 198 census rows, **0 illegal status tokens**, **0** rows
claiming `verified` without date + commit; 24 `verified` cards all carry `verified_at` +
`verified_against`; `AGENTS.md` / `routing.md` byte-identical twins.

---

## 5. Residual stubs

- **101 census stub rows** of 198 (97 `verified`). Concentrated where a card would restate a
  filename: 47 gate ids (12 carded by proxy through C7), 14 SP twins, 12 ADRs, 3 ghost commands,
  the accumulating `docs/` shelves. Intended resting state, not debt.
- **5 stub-status shelf contracts** — `skills-sp-inherited` (C4), `tests-and-evals` (C11),
  `research-library` (C13), `decision-records` (C14), `working-docs` (C15). Each names its shelf,
  its universe and why no cards, per the slice-2 ruling.
- **0 empty folders. 0 placeholder card files.** Promotion path unchanged: an editor who needs
  more than a filename promotes that stub and flips its `_index` row.

---

## 6. Next re-verify due

**Trigger, not a date.** Re-run this pass when **any** of:

1. **A hook file or `hooks/hooks.json` changes.** C6, C8 and `v01`-`v06` carry ~120 `path:line`
   citations into seven shell files; line numbers are the fastest-drifting thing in this map.
2. **`docs/catalog/hard-gates.json` gains or loses an id.** The 47 count is load-bearing in C7,
   the census (47 gate rows), `v09` and collision C-1.
3. **The four dirty files are committed, or `CLAUDE.md` / `docs/FEEDBACK.md` shift by more than a
   few lines.** D-3 makes every citation into them positional; a commit changes what the stamp
   means and should be re-stamped to the new SHA.
4. **A skill or agent is added, removed or renamed** — the 38/24/14 and 12 counts appear in the
   catalog, C3, C4, C5 and the census.
5. **Any card is promoted from `stub`**, which is the moment its claims first become load-bearing.

Absent any of those, the map's counts drift by design on the accumulating shelves
(`docs/research/`, `docs/plans/`, `docs/audits/`, `.framework-state/` logs) and a count mismatch
there is expected, not a defect.

---

**2026-08-17 addendum:** re-verify trigger FIRED — v2.9.0 release merged (`d83a4d9`: hook-contract retune touching user-prompt-submit/pre-tool-use/subagent-stop + 4 owner-added skills at `31b83e0`). Census refreshed same day (42 skills, C3 rows added); all other noun stamps still cite f6866c6 and are STALE for hook/gate/test nouns until the queued full re-verify runs. Do not cite hook-behavior claims from cards without checking the v2.9.0 diff.
