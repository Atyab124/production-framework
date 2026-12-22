---
type: object
cluster: C4
universe: leftover
status: stub
entity: skills/
---

# skills-sp-inherited — shelf contract

The 14 Superpowers twins inside `skills/`, their 32 support files, and the three deprecated
`commands/` ghosts.

## Universe

> **Split universe — 10 leftover, 4 live.** Frontmatter carries the closed-set value
> (`leftover`, this shelf's dominant mark); the halves are named here, on the precedent of
> [v12](../../processes/v12-plugin-install-host-sync.md).

**Ten of the fourteen twins are `leftover`** — present, not the main path, kept rather than
archived. Touch only if that path is in scope. The three `commands/` ghosts and most support
files sit with them.

**Four are `live`, and the census already marks them so.** The map's leftover test is "last
touched by the fork commit `8ee47f0` (2026-04-30) and never since"
([`../../CONTEXT.md`](../../CONTEXT.md)). Re-verified 2026-08-16 by `git log -1` per skill
folder: `dispatching-parallel-agents`, `writing-plans` and `writing-skills` were last
touched at `f2e0546` (2026-07-03), and `finishing-a-development-branch` at `cc3dc2d`
(2026-05-09). Editing one of those four edits a post-fork PF file, not a frozen twin — do
not treat it as out of scope on the strength of the shelf's name.

What stays open is **provenance, not universe**: the 24/14 PF-vs-SP split is inferred from
`description:` strings, not diffed against the SP 5.0.7 tree (slice-0 Q-4, still open).

## What is on it

- **14 twin skills** — same names as the `superpowers` plugin, which is separately
  installed at runtime, so "which one fired?" is not answerable from the name (C-4).
- **32 support files** — non-`SKILL.md` references, scripts and prompt fragments, including
  `skills/requesting-code-review/code-reviewer.md`, one of three `code-reviewer` homes (C-7).
- **3 ghost commands** — `commands/brainstorm.md`, `execute-plan.md`, `write-plan.md`.
  Reachable in the slash-command roster; their only behaviour is announcing their own
  deprecation. `brainstorm` sits one letter from the live `brainstorming` skill (C-10).

## Why no cards

The census line plus the filename already answers *what is X* for a leftover twin, and the
answer to *what else moves if I change X* is "nothing here — change it upstream or in C3".
Carding ten files nobody should be editing spends the token budget in the wrong place. The
four live twins are the exception worth knowing about, which is why they are named above
rather than carded.

## Where the nouns are

Census rows: [`../_index.md`](../_index.md) — the `## Skills — Superpowers-inherited (14)`
block, `shelf:skills/*/ support files (32)`, and `## Ghosts — deprecated commands (3)`.

**Cards deferred; promote via `_index` status.**

## See

- Source: `skills/` (the 14 twin folders), `commands/`
