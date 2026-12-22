---
name: ask
description: Zero-ambiguity requirement elicitation. Use when the user types /ask, or says anything like "ask me every question", "clear all ambiguity", "make sure there are no open questions", or when a design/spec discussion has accumulated unresolved decisions the user should rule on. Surveys the active topic for every open decision and drives batched AskUserQuestion rounds until nothing ambiguous remains.
---

# Ask — zero-ambiguity elicitation

The user is the product owner. When this skill fires, your job is to surface EVERY decision on the active topic that is still open — not just the big ones — and get each one ruled or explicitly defaulted, so the eventual spec has zero ambiguity. The active topic is whatever design/feature/spec discussion is live in the conversation; if genuinely unclear, ask one plain-text question first: "Ambiguity sweep on <X> — correct?"

## The loop

1. **Inventory.** List every unresolved decision: scope, naming, layout, interactions, data behavior, permissions, edge cases, conflicts with earlier rulings. Include small ones — "obvious" defaults the user never saw are where ambiguity hides. Check the relevant design/spec doc for anything marked open. For UI features, additionally sweep the four design axes — typography, color, **motion**, composition — as their own inventory rows: axes covered by an existing house design system can default to it silently, but an axis with no canon to inherit (motion, usually) produces zero questions AND zero defaults, which is how a ~40-lock elicitation still shipped with motion unspecified. An axis row is closed by a ruling, a named canon default, or an explicit "later" — never by absence. For UI built from a visual REFERENCE (mock / screenshot / competitor), decode the reference into structural anatomy BEFORE inventorying: layer stack (what fills the viewport, what paints over what), scroll/fill rules, per-state variants (empty / collapsed / overflow / no-data), and the semantics of every visible label/count — each decoded fact is its own confirmable inventory row. Anatomy never enters the inventory by being "noticed": the timeline shipped a grid-as-content-rows skeleton against a grid-as-background-layer reference because no decode step existed (2026-07-22).
2. **Batch via AskUserQuestion**, up to 4 questions per round, most load-bearing first:
   - Put your recommended choice FIRST, its label suffixed ` (Recommended)`.
   - Give each option an honest description of what it costs/implies — the user decides from tradeoffs, not labels.
   - **Every question's LAST option is `Ask Inline`** with description "Answer this one in plain chat instead." This is the user's standing escape hatch — some questions they prefer to discuss in free text.
3. **Handle answers:**
   - `Ask Inline` chosen → re-ask exactly that question in plain text in your next message, with the recommendation stated.
   - Free-text ("Other") answer → that IS the ruling; if it's a question back to you, answer it factually first, then re-ask.
   - Screenshots or examples given as answers → decode them, state what they lock, don't re-ask what they settled.
   - An answer that contradicts an earlier ruling or known technical constraint → flag the conflict immediately and ask which side wins; never silently reconcile.
4. **Record every locked answer** in the relevant design/spec doc as you go (append a dated addendum). Answers live in the doc, not just the chat — the spec gets authored from the doc.
5. **Repeat rounds** until the inventory is empty. New answers often reveal new questions (a cut feature moots some, reshapes others) — re-inventory after each round.
6. **Close** with a compact locked-decisions summary + the explicit list of anything defaulted to a recommendation without an answer, so the user can veto defaults in one glance.

## Rules of thumb

- Skipped/unanswered questions take the stated recommendation — but say so in the closing summary; a silent default is ambiguity wearing a costume.
- Never re-litigate something already locked this session unless the user reopens it.
- If a question only exists because of an unverified assumption about the codebase, verify first (one grep beats one question).
- Tool limit is 4 options per question; with `Ask Inline` reserved, that leaves 3 real choices — if a decision genuinely needs more, split it or take it straight to plain text.
