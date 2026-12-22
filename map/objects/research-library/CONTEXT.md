---
type: object
cluster: C13
universe: live
status: stub
entity: docs/research/
---

# research-library — shelf contract

`docs/research/` is the accumulating output shelf of the research cycle: 65 documents at
this snapshot (the census counted 64 on the same day — the shelf drifts by design).

## Universe

**live**, and growing. Every research cycle lands one more file here. Nothing on this shelf
is enforced or read by a hook; the shelf is a record, not a mechanism.

## What is on it

- **12 `agent-design-*.md`** — one design study per sub-agent. The study specifies the
  agent; `agents/<name>.md` is the artifact (C-12 — do not mistake the study for the agent).
- **14 `skill-design-*.md`** — the same relationship for skills.
- **~39 one-off cycle outputs** — comparisons, framework validations, adoption studies.
- **2 documents with standing authority**, called out in the census: the citation manifest
  and `enterprise-multi-agent-architecture.md` (the N=7 validation the binding rule leans on).

## Why one card and not sixty-five

Exactly one document on this shelf is *binding*:
[`sp-anthropic-citation-manifest.md`](sp-anthropic-citation-manifest.md) has a full card,
because root `CLAUDE.md:28` delegates THE BINDING RULE to it and a PR can be rejected
against it. The other 64 are outputs — an editor asking "what is X" about them is answered
by the filename plus the census line. Carding them would duplicate their own titles.

## Where the nouns are

Census rows: [`../_index.md`](../_index.md) — `shelf:docs/research (64)`,
`doc:docs/research/sp-anthropic-citation-manifest.md`,
`doc:docs/research/enterprise-multi-agent-architecture.md`.

**Cards deferred; promote via `_index` status.** If an editor needs more than a filename
from one of these documents, promote that stub to a card here and flip its `_index` row —
do not add a second card for the shelf as a whole.

## See

- Source: `docs/research/`
