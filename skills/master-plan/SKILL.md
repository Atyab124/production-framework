---
name: master-plan
description: (Invoke as /master-plan — renamed from /plan 2026-07-29 to avoid colliding with Claude's built-in plan mode.) Turn a batch of verified bugs/features into a SELF-CONTAINED cold-start builder spec per the wave discipline — per-deliverable verified root cause + exact directive + acceptance, disjoint-write-set lanes, standing invariants, with the cold-start executability check run per lane IN-FLOW while the plan is written (Atyab ruling 2026-08-05 — no post-plan gate stage; the former axes and enterprise-deviation gate workflows are deactivated, their questions answered during authoring). Every lane's check passes before ANY builder is dispatched. Use whenever the user says "plan this", "spec this wave", "builder spec", "cold-start spec", "prep these for builders", or is about to dispatch builders on any multi-item batch — and ALSO when the user asks "are these planned well enough to build?" (the answer is this skill's checklist). Not for product discovery or architecture exploration — inputs must already be verified findings and locked rulings.
---

# Plan — cold-start builder specs (wave discipline)

The goal: a builder executes their lane with ZERO context beyond the spec. No conversation history, no other docs, no guessing. If a competent stranger would have to ask a question, the spec has failed — and it's the spec author's failure, not the builder's.

Why this shape exists (paid for in incidents): specs written from memory ship wrong fixes (verify-before-claiming); delegated spec-writing drifts from ratified decisions; unattested "build new X" directives fork existing code; feature-checklist acceptance ships wrong anatomy on visual surfaces; specs that skip the cold-start gate burn build rounds on questions the author couldn't see; and specs whose unproven facts (a retired table, a stale rebuild base, an unswept consumer) make the gate reader the FIRST verifier burn a round per fact (W5 2026-08-10, five rounds).

## Preconditions — refuse to spec until these hold

1. **Verified root causes only.** Every item carries file:line evidence from an inspection/debug pass (verdicts doc, debugger report) — reproduced behavior or decisive code evidence. A symptom without a root cause goes back to inspection, never into a spec.
2. **Rulings locked.** Every product decision the fix depends on has an explicit ruling. If any are open, run the /ask elicitation FIRST — a spec must never bake a guess ("recommended default" is only acceptable if the ruling round explicitly defaulted it).
3. **Canonical map answered.** For each item: "where does the canonical implementation of this capability live?" (reuse/extend it — never fork). Any directive introducing a NEW module/helper carries an inline attestation: `NONE found (searched: <greps/paths>)` — authored BEFORE the directive. An unattested NEW-X is an automatic cold-start blocker.

## Pre-flight fact census (authoring time; Atyab ruling 2026-08-10)

The check agents are a BACKSTOP; they must never be the first to verify a fact. The W5 lifecycle wave burned 5 gate rounds on one disease: load-bearing claims written from memory and first checked by the gate reader. Preconditions 1-3 force proof for root causes and NEW code only; everything else a directive relies on was legally unproven. Close that: every load-bearing noun a directive depends on (table, column, RPC, helper, flag, copy string, test pin, base file) carries a one-line inline proof authored WITH the directive: the grep, live query, or file:line that shows it holds. A cited entity without its proof line is a spec defect with the same standing as an unattested NEW-X. Five checks, each bought with a real gate round:

1. **Liveness.** Anything the fix reads, writes, or notifies through is proven alive: writers exist, not retired, actually populated. (W5 r1: delete notifications targeted a retired table with zero writers; one query would have shown it.)
2. **Provenance.** A directive that rebuilds or replaces an artifact proves its base IS the live canonical body (live-vs-file compare), never a historical file. (W5 r1: rebuilding a DB function from an old migration file would have silently reverted two later security fixes.)
3. **Consumer census, tests and flag states included.** Changing or repurposing ANY rule, helper, string, or regex requires the full consumer grep across src/ AND tests/ (pinned literals are consumers) AND every flag/permission state the surface renders under, each consumer dispositioned inline. (W5 r2: repurposing a permission helper would have stripped admin edit rights; r4: a gate regex was pinned in three suites, the spec listed one; r1: the target menu never renders with the flag off.)
4. **Sibling-wave interference.** Sweep the spec's write-set and vocabulary (audit verbs, error keys, migration slots, schema objects) against every in-flight wave and freshly landed migration before freezing directives; re-census anything shared. (W5 r2: the spec invented audit verbs a parallel wave's migration already emitted differently.)
5. **Intake traceability.** A mechanical intake-item to deliverable-ID table with zero orphans, written before any D-section. (W5 r1: one ratified item had no deliverable section at all.)

Proportionality: a proof is ONE line, and a fact already evidenced by the root-cause pass needs no second citation. The census exists for the facts a directive RELIES on that the evidence pass never touched; re-proving what is already cited is ceremony, not rigor.

## Four axes every spec must answer (standing directive 2026-07-27; enforcement re-homed 2026-08-05)

Every plan accounts for these four — per deliverable where relevant, and explicitly, not by vibes. These are AUTHORING-TIME obligations: no separate gate runs them anymore (Atyab 2026-08-05 — the former axes-lens and enterprise-deviation gate workflows are deactivated). The in-flow cold-start check below is where they are enforced: a deliverable whose axes answers are missing is a BLOCKING question, same as any other guessable fact. Write them as you write the deliverable, not as a cleanup pass:

1. **Modularity.** The write-set stays inside the capability's owning module plus declared canonical seams. A deliverable that can't ship without touching foreign modules gets re-scoped, never silently widened. Extension points beat edits: adding a case to a switch-forcing surface extends a registry, consumers are never edited per-case.
2. **Scalability.** Wherever a fix adds/changes a query, loop, or fan-out: state the scale math against the project's configured targets (rows × tenants × frequency — multiplication, not adjectives). Pagination, indexes, no N+1, batch-over-loop. A UI-only fix may say "no data-path change" — but must say it.
3. **Canonicalisation.** Already a precondition (§3 above): name the canonical implementation being extended; NEW anything carries the searched-attestation; forks are defects.
   **Control-level ledger (added 2026-08-10, Atyab ruling).** The module-level question ("where does the capability live?") is not enough — the 2026-08 channels wave answered it correctly and still shipped 9 QA bugs, most of them control-level forks that walked straight through the gate: a picker re-implemented reset behavior another mount got free from unmounting; priority options hand-rolled per surface; a filter toolbar mounted on a surface with no filter consumer; a self-assign flag hardcoded per page instead of derived from the surface's mode. So every deliverable that adds or mounts UI carries a **component ledger**: one row per interactive control (picker, select, option renderer, toolbar, list shell, dialog) naming the canonical component consumed — and any mount of a canonical CONTAINER states which half of its contract this surface satisfies (e.g., a task-list mount names its filter-consumer shell or explicitly declares chrome-suppression; a create surface names where its defaults derive from). A control with no ledger row, or a container mount with no contract answer, is a BLOCKING question in the in-flow cold-start check — same standing as an unattested NEW-X.
4. **Documented precedent in similar software.** Any deliverable introducing a NOVEL interaction model, semantic, or data behavior cites how documented implementations in comparable products handle it (the project's research roster; ≥3 anchors for big semantics, one honest check for small ones) — or states the deliberate divergence and why. Mechanical fixes inheriting an existing in-repo pattern may cite that pattern instead.

In the spec skeleton, cover axes 1–2 inside each **Fix** directive and axis 4 inside **Ruled decisions** (rulings born from research cite it); a spec-level "Axes" line per deliverable is fine when it reads cleaner.

## Authorship rule

The main session (CTO seat) writes the spec PERSONALLY from the verified inputs. Agents verify specs; they never write them — delegated spec-writers drift from ratified decisions. Fan out agents only for missing evidence (a grep, a picker mechanism, a live probe), never for the authoring.

## The spec file

Location: `docs/plans/qa-waves/wave-<name>-spec.md` (or the project's plans dir). One file per wave. Worked example that passed the gate: `docs/plans/qa-waves/wave-due-2026-07-27-spec.md` (Acme).

Exact skeleton:

```markdown
# Wave spec — <name> (SELF-CONTAINED; builders need nothing else)
Repo path · branch + HEAD at spec time · evidence source pointer (builders must NOT need to open it — every fact is inline)

## Standing invariants (apply to every deliverable)
INV-1 canonical-only (fix the named canonical implementation; forking a sibling copy is a defect)
INV-2 out-of-scope findings are REPORTED, never fixed inline
INV-3..N project rules that bind builders (optimistic-UI stays optimistic; visible error feedback;
        the project's filtered build/test wrappers; no new deps/migrations/forbidden dirs)
INV-last per-deliverable attestation in the handover: "extended <canonical X>" or "NONE (searched: …)"

## Parallelization map
Table: Lane | Deliverables | Write-set (exact files)
RULE: lanes are formed by WRITE-SET INTERSECTION, nothing else. Two deliverables sharing ANY file
merge into ONE lane (internally sequenced by one builder). Disjoint lanes run in parallel.
Tests-dir additions are exempt (namespaced per deliverable).

## Intake map
Every intake item mapped to its deliverable id(s). Zero orphans (fact-census check 5).

## D<n> — <title> (<tracker id>, <size>) [lane tag if merged]
**Root cause (verified):** the mechanism, quoting file:line from the evidence pass — never paraphrased from memory.
**Ruled decisions:** any product ruling this fix implements, stated inline (builders don't know the chat).
**Fix:** the exact directive — what changes, WHERE (file:line), what is explicitly NOT touched,
which canonical thing is extended. Include the critical guards (the edge the fix must not break).
**Fact census:** one proof line per load-bearing entity the directives rely on (liveness /
provenance / consumers incl. tests + flag states / sibling-wave sweep), each citing its grep,
query, or file:line.
**Acceptance:** the reporter's own repro steps → expected outcome, concrete enough to execute verbatim.

## Wave-level regression scope
Every feature sharing the touched files/data/actions — what a wave-close QA re-tests.

## Verification (wave close)
Verify tier PER LANE, stated here (missing tier = blocking): migrations / visibility predicates /
authz lanes = full multi-lens fleet; mechanical UI or copy lanes = ONE spot-check reader
(Atyab ruling 2026-08-10: verification depth scales to blast radius, not to habit).
Filtered typecheck + test wrappers green: ONE full-suite run on the settled tree at wave close;
builders run only their lane's suites (re-running an unchanged tree's full suite is waste) ·
live app-layer QA steps (test org, login recipe path, screenshots dir) · handovers cite
attestations + out-of-scope findings.
```

Per-deliverable field checklist (all seven or it's not done): tracker id + size · verified root cause with file:line · rulings inline · exact fix directive with negative space ("do NOT…") · write-set (rolled up into the lane map) · acceptance in the reporter's words · fact-census proof lines for every load-bearing entity the directive relies on.

**UI-from-reference items** (mock/screenshot/competitor parity): the spec additionally freezes a decoded anatomy contract — layer stack (what fills the viewport, what paints over what), scroll/fill rules, per-state variants (empty / collapsed / overflow / no-data), and the semantics of every visible label/count. Feature-checklist acceptance alone is invalid for visual surfaces; QA adds a pixel-pair vs the reference.

## The in-flow cold-start check (the ONLY check; run it WHILE writing — Atyab ruling 2026-08-05)

Why in-flow: a post-plan gate stage found defects only after the whole spec was assembled, so every finding cost a full re-gate round and the ceremony tail grew with the wave. Checking each lane as its text is finished surfaces the same questions while the author still holds that lane's context — same rigor, no tail. The former Gate 2 (canonicalisation / scalability / modularity lenses) and Gate 3 (enterprise deviation register) are DEACTIVATED as separate gates: their questions are answered during authoring via the Four Axes section above, and the cold-start reader enforces that they were (item 4 in the prompt below). The lens history is kept in this file's git log; the durable lesson is front-loaded into the axes text.

Mechanics:
- As each lane's text is FINISHED (or in small batches), fan out ONE fresh read-only agent for that lane via `Workflow` `parallel()` (schema-forced verdicts) while authoring continues on the next lane. Scoped agents, never one monolithic reader — a single agent reading every lane serially dilutes attention exactly where depth matters (ratified 2026-08-04).
- The spec is DISPATCH-READY only when EVERY lane's check reports zero BLOCKING. Findings are spec defects the author fixes personally (never "the builder will figure it out"), then re-checks THAT lane with a fresh run — never resume a cached gate run: cached results would grade the old text and return stale PASSes.

Per-lane prompt:

```
COLD-START GATE — LANE <X> ONLY (read-only; you change nothing). Judge fresh.
You are a builder about to EXECUTE lane <X> of the wave spec at: <spec path>
Read the spec's normative header block, invariants, parallelization map, and YOUR lane.
Open the lane's named annexes and ONLY the code files its directives cite (solely to
verify the file:line claims still hold at HEAD).
1. Could you execute with ZERO additional context?
2. BLOCKING = a fact you would have to guess (missing path, ambiguous directive, stale
   claim pointing at different code, undefined term, contradiction, missing acceptance).
   Style preferences are NOT blocking. Line drift ±30 with unambiguous surrounding code
   is NOT blocking ("drift, resolvable"). A deliverable marked DEBUG-FIRST or SEQUENCED
   after a named checkpoint is not blocking for that reason alone.
3. MISMATCH = spec claim that no longer matches the code (quote it).
4. AXES: does each deliverable answer its four axes — write-set containment (modularity),
   scale math or an explicit "no data-path change" (scalability), named-canonical-or-
   attestation (canonicalisation), precedent-or-ruled-divergence where the behavior is
   novel? A missing axes answer is BLOCKING — no other gate exists to catch it.
5. FACT CENSUS: every load-bearing entity a directive relies on (table, helper, flag,
   copy string, test pin, base file) carries its inline proof line per the spec's
   Pre-flight fact census (liveness, provenance, consumer census incl. tests + flag
   states, sibling-wave sweep, intake traceability). A cited entity with no proof
   line is BLOCKING; you verify the proof EXISTS and spot-check it, you do not
   perform the discovery yourself.
Return: lane verdict PASS/FAIL + one row per deliverable/finding. Terse.
```

Treat every check question as a spec defect, not reviewer pedantry — the question a check agent asks is the question a builder would have guessed at silently.

## After the checks

Dispatch one builder per lane, in parallel, each prompt containing: the spec path, THEIR lane's deliverable ids, the lane write-set as their file scope, and the instruction that the spec IS the contract (no re-planning, no re-research, out-of-scope findings reported back). Wave close runs the spec's Verification section before anything is called done.
