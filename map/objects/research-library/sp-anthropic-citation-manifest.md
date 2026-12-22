---
type: object
cluster: C13
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: docs/research/sp-anthropic-citation-manifest.md
---

# SP + Anthropic citation manifest

The one document in `docs/research/` that is **binding rather than advisory** — root
`CLAUDE.md:28` names it "the source of truth" for THE BINDING RULE, and a feature with no
row in it is rejected.

## Why this shape

**It is a legitimacy ledger, not a research output.** Every other file on the research
shelf answers "what do others do?"; this one answers "may this feature exist?" The rule it
serves is stated at `CLAUDE.md:21-39`: every feature must cite either a Superpowers 5.0.7
precedent (exact path + snippet) or an Anthropic quote with URL and verification date, and
the choices for a feature with neither are find-a-citation, redesign, or drop.

Its most valuable section is the one that admits failure. **Part 4 lists seven gaps**
(`:307`) — features that have *neither* an SP precedent nor a direct Anthropic citation,
each named and kept rather than quietly justified. GAP-1 is the N>=3 binding rule itself,
disclosed at `:315` as "a PF invention". A manifest that only recorded successes would let
inventions launder themselves as citations; this one keeps a standing list of what is
PF-original, which is why it can be trusted as an authority at all.

The split at Part 1 / Part 2 is a source-quality split, not a topic split: Part 1 was read
directly from a local SP 5.0.7 cache (`:20`), Part 2 is tagged "via WebSearch synthesis of
canonical URLs" (`:54`) with a re-verification index at `:473`. The document discloses its
own fetch method rather than presenting all citations as equally verified.

## Shape

- 541 lines, dated 2026-04-29 (`:3`); added at commit `4157f24` (2026-05-09).
- `## Binding Rule` (`:7`) — the rule this repo's `CLAUDE.md` points at.
- `## Source-fetch methodology` (`:13`) — how each part was obtained.
- `## Part 1: Superpowers Precedents` (`:20`) — read from the local SP 5.0.7 cache.
- `## Part 2: Anthropic Guidance Citations` (`:54`) — 17 numbered patterns, 2.1 through
  2.17, each mapping a PF mechanism to a quoted Anthropic source.
- `## Part 3: PF v2 Feature -> Citation Map` (`:240`) — the lookup table the PR checklist
  uses.
- `## Part 4: Gaps` (`:307`) — GAP-1 to GAP-7, features with neither citation type.
- `## Sources Index` (`:473`) — canonical URLs for re-verification.
- `## Part 5: v2.2.0 Additions` (`:519`) — appended, so the doc grows by release.
- Referenced by root `CLAUDE.md` at `:28`, `:48` and `:153`, by six of the twelve agents
  (`agents/architect.md:260`, `database-engineer.md:286`, `post-mortem.md:170`,
  `qa.md:107`, `researcher.md:83` and `:244`, `sre-devops.md:10`), and by four skills.

## Connected to

- **owns:** `doc:docs/research/sp-anthropic-citation-manifest.md`
- **owned-by:** root `CLAUDE.md` THE BINDING RULE (C1) — the manifest has authority only
  because that section delegates to it.
- **joins:** `agents` (C5) — six agent prompts cite it as their citation authority ·
  `skills-pf-core` (C3) — `enterprise-research-first` is GAP-1's subject ·
  `decision-records` (C14) — `adr:001-7-gap-decisions` G1 rules on the N>=3 rule ·
  `doc:docs/research/enterprise-multi-agent-architecture.md`, the N=7 validation the rule
  leans on
- **looks-like-but-is-not:** the other 63 documents in `docs/research/` — they are outputs
  of the rule, not sources of it. Citing `docs/research/agent-design-qa.md` in a PR does
  not satisfy the binding rule; only a manifest row does.

## If you change this

- **Hits:** adding a row hits the PR checklist immediately — `CLAUDE.md:59` requires every
  new skill/agent/convention to map to one, so a new row is what unblocks a feature.
  Changing this file is itself PR-gated (`CLAUDE.md:48` lists it under "What Requires a
  PR"), unlike the rest of `docs/research/`, which can ship direct. Moving or renaming it
  hits eleven referencing files by hardcoded path.
- **Does not hit:** **anything at runtime.** The obvious wrong next noun is
  `docs/catalog/hard-gates.json` — the `enterprise-citation-rule` gate enforces "researcher
  returned <3 citations", which is a count check in the hook; it never opens this manifest.
  Adding a citation row does not create, activate, or relax a gate.

## Surfaces

| Surface | Role |
|---|---|
| Humans reviewing a PR | look up the feature's row before merging |
| `agent:researcher` | routed here before WebFetching anthropic.com (`researcher.md:83`) |
| 5 other agents | cite it as the citation authority |
| Hooks | none — no hook reads this file |

## See

- Source: `docs/research/sp-anthropic-citation-manifest.md`
