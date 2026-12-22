---
type: object
cluster: C5
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: agents/
---

# Agents

The 12 sub-agent system prompts, plus the 12 `agent-design-*` studies in `docs/research/`
that specify them.

## Why this shape

**An agent file is a system prompt with a model attached, and nothing else.** Each of the
12 files carries exactly three frontmatter keys — `name`, a block-scalar `description` with
worked dispatch examples, and `model` at line 5 of every file (`agents/architect.md:1-5`).
The model choice is per-agent and deliberate: six run `opus` (architect, code-reviewer,
database-engineer, qa, researcher, security-compliance), six run `sonnet` (builder,
debugger, post-mortem, product-manager, sre-devops, ux-design). Judgement roles get the
bigger model; execution roles get the faster one.

**There is no `cto.md`, and looking for one is the classic wrong turn (C-3).** The CTO is
the entry session's own role, installed at runtime by `hooks/session-start:114`, not a
dispatchable sub-agent. Twelve files is the complete set; finding nothing is the correct
result.

The `description` block is doing dispatch routing, not documentation — it is what the
parent session reads to choose an agent, which is why every file spends its opening lines
on `<example>` dispatch transcripts rather than on capability prose.

## Shape

- `agents/*.md` — 12 files, 4.8 KB (`code-reviewer.md`) to 24.9 KB (`architect.md`).
- Frontmatter: `name`, `description`, `model` — `model:` verified at line 5 of all 12.
- `docs/research/agent-design-*.md` — 12 studies, one per agent (count verified against
  `docs/research/`). The study is the *design record*; the agent file is the artifact.
- Dispatch is gated before the agent ever starts: `worktree-preflight` and
  `builder-execute-verb-scope` at `hooks/pre-tool-use:306`, scope intersection at `:373`,
  the dispatch record written at `:444`, and the `output_files:` ledger at
  `hooks/v2-6-helpers.sh:44`.
- `agents/researcher.md:46` reads `docs/specs/<feature>.md` — ghost here, live downstream.

## Connected to

- **owns:** all 12 `agent:*` census rows · the 12 `agent-design-*` docs inside
  `shelf:docs/research` (C13)
- **owned-by:** the CTO entry session — agents exist only as dispatch targets.
- **joins:** `hooks-runtime` (C6) gates every dispatch and verifies every declared output ·
  `gates` (C7) — several gates key on `trigger.agent` · `framework-state` (C8) holds
  `active-agents.jsonl` and `expected-outputs.jsonl` · `skills-pf-core` (C3) supplies the
  skills agents invoke by name
- **looks-like-but-is-not:** `agents/code-reviewer.md` is one of **three** `code-reviewer`
  homes (C-7) — the others are `skills/requesting-code-review/code-reviewer.md` (a prompt
  fragment, C4) and the external `pr-review-toolkit:` / `feature-dev:` twins in the runtime
  roster. Also: `docs/research/agent-design-researcher.md` is the *study*, not the agent
  (C-12).

## If you change this

- **Hits:** editing an agent's `description` hits dispatch routing — the parent session
  picks agents by reading it. Changing `model:` hits cost and latency of every dispatch of
  that role. Renaming an agent file hits `scripts/structural-check.sh:98`, which fails on a
  `production-framework:<name>` reference with no `agents/<name>.md`. Adding a new agent
  hits C6, because dispatch-time gates match on agent name.
- **Does not hit:** **the agent's runtime permissions or output contract.** The obvious
  wrong next noun is `agents/<name>.md` again when what you actually need is the dispatch
  prompt: `output_files:` and `scope_write:` are declared *per dispatch* and parsed from
  the prompt (`hooks/v2-6-helpers.sh:52`, `hooks/pre-tool-use:381`), not from the agent
  file. Editing the agent body cannot widen or narrow its write scope.

## Surfaces

| Surface | Role |
|---|---|
| CTO entry session | reads `description` to route, dispatches by name |
| `hooks/pre-tool-use` | gates dispatch; records scope declarations (`:444`) |
| `hooks/subagent-stop` | verifies declared `output_files:` exist; may `block` |
| `docs/research/agent-design-*` | the design record humans revise first |
| Humans | author; PR checklist applies per agent |

## See

- Source: `agents/`
- As-built: `docs/research/agent-design-*.md` (12 studies)
