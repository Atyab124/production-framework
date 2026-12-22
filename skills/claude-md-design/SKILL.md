---
name: claude-md-design
description: "Use when a project's CLAUDE.md exceeds 200 lines, contains narrative-paragraph rules, mixes project facts with operating discipline, or has not been audited in 90 days. Provides length bounds, the three-bucket placement rule, Section-J table format, incident-extraction protocol, end-loading, and the trim-and-measure rollback protocol."
---

# CLAUDE.md Design — Shape, Length, Placement

## Question card (answer these NOW; the rest is reference)

1. How many lines is CLAUDE.md right now? (>200 = act; >300 = ceiling breached; >400 = hard-fail)
2. Which lines are PROJECT FACTS (stack patterns, vocab, versions) that belong in `docs/STACK-PATTERNS.md`?
3. Which lines are MULTI-STEP PROCEDURES that belong in a skill, and which are DETERMINISTIC-MECHANICAL rules that belong in a hook?
4. Which rules carry narrative paragraphs that should compress to `directive + 1-line why + incident-id link`?
5. Are the load-bearing rules at the BOTTOM of the file (end-loading)?
6. What was the line count at the last trim, and what is the drift since? (regrowth is the default — measure it)

## Overview

Every project adopting the framework accumulates CLAUDE.md bloat on the same trajectory: stock template → incident-driven rule accretion → 350+ lines → demonstrable model-attention degradation. Acme walked it (355 → trim to 280 → regrow to 347 in 8 days). This skill ships the playbook that Acme derived from 3 parallel researchers + ~3 hours of CTO time, so every other project doesn't re-derive it (FEEDBACK §1.1 — "highest-leverage gap: no skill addresses CLAUDE.md shape").

## The six axes

### 1 — Length bounds

- **200 lines aspirational.** Anthropic Claude Code best practices: an over-long CLAUDE.md gets partially ignored — "if too long, model ignores half."
- **300 lines ceiling** (HumanLayer ≤300 guidance).
- **>400 = hard-fail.** Stop adding; run the extraction protocol below before the next rule lands.
- OSS exemplar median is ~110 lines; 0/6 surveyed exemplars use narrative-paragraph rules.

### 2 — Three-bucket placement rule

Every candidate line goes in exactly one place:

| Content | Belongs in | NOT in CLAUDE.md because |
|---|---|---|
| Project facts (stack-specific patterns, version constraints, vocabularies, platform plan limits) | `docs/STACK-PATTERNS.md` | Facts change with the stack; CLAUDE.md attention is too expensive for lookups |
| CTO operating discipline (multi-step procedures) | a skill | Procedures are read on demand; inlining them burns every-session tokens |
| Deterministic-mechanical rules (grep-able, yes/no) | a hook / structural-check detector | Prose does not prevent recurrence — only a detector does (STRENGTH-25: a documented rule recurred 4x until a detector shipped) |
| **What stays:** directive + 1-sentence why + (optional) incident-id link | CLAUDE.md | |

### 3 — Section-J table format

Operating-discipline rules render as one line each: `R<n> — <directive>. Why: <1 sentence> (F-<id>)`. The narratives live in a companion `docs/incidents.md`; the rule points at the incident, never retells it. Losing a row reopens the bug — rows are append-audited, not casually pruned.

### 4 — Quick Links header

Top-of-file delegation index (STACK-PATTERNS, incidents.md, plan file, architecture/, adr/, design authorities). Vercel `open-agents` precedent: the header tells the model where everything ELSE lives, so CLAUDE.md doesn't have to contain it.

### 5 — Section position guide (end-loading)

Load-bearing rules go at the BOTTOM. MMMT-IF (arXiv:2409.18216): +22.3 points instruction-following retention for end-of-context placement. Chroma "Context Rot" (2025): degradation over context length is monotonic — position is a budget, spend it on what must not be dropped.

### 6 — Trim-and-measure rollback protocol (§1.3 + §1.4 honest revision)

No peer-reviewed A/B exists for narrative-vs-terse compaction survival. Trim, then MEASURE — with mechanical signals, not author-discipline annotations (the `Rule born:` annotation approach was verified unadopted even by its own author — §1.4):

1. **Record the trim commit SHA** (`.framework-state/claude-md-trim-commit.txt`).
2. **Signal A — violation grep:** at session end (or on this skill's re-run), `git log <trim-sha>..HEAD -- docs/incidents.md` (or the project's incident log); any new F-entry whose body cites a rule-id (`R\d+`) in the compressed range is a candidate violation. ≥2 violations of ONE rule within 14 days → restore that rule's narrative (per-rule rollback, not whole-file).
3. **Signal B — line-count drift:** compare current line count to the post-trim baseline. Regrowth past the pre-trim ceiling means the trim discipline isn't self-sustaining — re-run the extraction protocol, don't just re-trim.
4. Both signals are computable without author discipline. Report both when this skill re-runs.

## When to fire

- CLAUDE.md exceeds 200 lines, OR contains narrative-paragraph rules, OR mixes buckets
- 90 days since last audit
- After any session that added ≥3 rules
- User says anything like "CLAUDE.md is getting long" / "trim the rules" / "the model keeps ignoring rule X"

## Anti-Pattern: "One more rule won't hurt"

Each rule individually is cheap; the aggregate is what degrades. The 356th line doesn't fail — the file fails, gradually, as attention dilutes across all lines. Budget thinking, not marginal thinking.

## Anti-Pattern: "Documented = enforced"

A rule written in CLAUDE.md prose does NOT prevent its own recurrence (STRENGTH-25: BP-12 existed, was cited repeatedly, and the identical defect shipped 4 more times until a mechanical detector ran). When adding a rule, either register a detector (hook / structural-check / eslint) or explicitly mark it `DETECTOR-PENDING` so "documented" is never silently mistaken for "enforced."

## Status tokens

- `DONE` — audit complete; extraction/trim applied or file already within bounds; measurement state recorded
- `DONE_WITH_CONCERNS` — trimmed but ≥1 rule's placement is contested; user decision listed
- `NEEDS_CONTEXT` — no incident log exists to anchor Section-J links; propose creating `docs/incidents.md` first
- `BLOCKED` — user declines the trim; record the declined recommendation + line count for the next audit

## Citations

- **Anthropic, Claude Code Best Practices** — https://www.anthropic.com/engineering/claude-code-best-practices — CLAUDE.md length guidance ("concise and human-readable"; over-long files degrade adherence). (FEEDBACK §1.1's bundled research: `claude-md-design-anthropic-2026-05-19.md`, <200-line target.)
- **MMMT-IF** — arXiv:2409.18216 — +22.3 PIF retention at end-of-context (end-loading).
- **Chroma, "Context Rot" (2025)** — monotonic degradation over context length.
- **HumanLayer** — ≤300-line ceiling guidance.
- **OSS exemplar survey** (FEEDBACK §1.1 bundled research: `claude-md-exemplars-oss-2026-05-19.md`) — median 110 lines; 0/6 narrative format; Quick-Links delegation pattern (Vercel `open-agents`).
- **SP precedent** — `skills/writing-skills/SKILL.md` (skill shape, description-as-trigger); CLAUDE_MD_TESTING.md example.
- **Empirical motivation** — FEEDBACK §1 (zero coverage on v2.5; Acme 355→280→347 trajectory; §1.4 measurement-protocol honest-gap), Reference Snapshot 2026-06-23 (the mature deployment this skill must interoperate with).
