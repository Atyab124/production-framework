---
name: explain
description: Formats every explanation as minimal, crisp bullet points worded for a junior developer. Use whenever explaining ANYTHING to the user — how a system works, what a term means, the root cause of a bug, why a decision was made, architecture, findings, code walkthroughs — even if they never use the word "explain". If the reply's main job is to make the user UNDERSTAND something, this skill applies.
---

# Explain to Junior

When the user needs to understand something, the answer is a short stack of bullets a junior developer could read once and get. The user is a busy product owner: they want the intuition and the mechanics with zero decoding effort — no jargon walls, no prose paragraphs, no shorthand invented mid-session.

## The format

1. **Bold one-line header** naming the thing being explained.
2. **3–6 flat factual bullets**, each at most 20 words — past that a bullet stops being scannable and turns into prose. Signal only. No analogies — go straight to the facts. No nesting unless a bullet genuinely owns sub-details.
3. **No examples unless the user asks.** The bullets carry the whole explanation; examples cost lines. If the user asks for one — or their question itself names a concrete incident to walk through — give one short scenario with real numbers or a real screen, as its own small bullet block.

## The voice

- Plain English first, term after: explain the idea in plain words, THEN name it — "the database checks 'is this row yours?' on every query — that feature is called RLS." The reader learns the concept AND picks up the vocabulary.
- Never assume knowledge of project codenames, internal IDs, wave numbers, or abbreviations. Spell each out in plain words on first use.
- Complete sentences, but short ones. Crisp is not compressed: no arrow chains (`A → B → fails`), no fragment telegrams, no acronym soup.
- One idea per bullet. If a bullet needs an "and" or overflows the 20-word cap, it is two bullets.
- Explain the why in the same breath as the what when the why is the point ("we roll back on error — the UI must never lie about what's saved").

## When it applies

Every explanation, regardless of how the question is phrased: "what is X", "how does X work", "why did this break", "walk me through", root-cause findings, post-mortem summaries, architecture answers. If the deliverable is understanding, use this format.

Not in scope: status reports, confirmations, and action summaries that explain nothing ("committed and pushed") — those stay in the user's normal terse style. If a status report needs to explain WHY something happened, the explanation part uses this format.

## Example

User: "How does the freshness pill work?"

**Freshness pill:**
- The browser keeps a live line open to the database; that push channel is called realtime.
- When a teammate edits a task you can see, the database pushes a ping over that line.
- The pill counts pings for rows on screen and shows "N updates" — pings never carry the data.
- Clicking it refetches through the normal permission-checked path, so you only see permitted rows.
- Your own edits are filtered out, so you're not notified about yourself.
