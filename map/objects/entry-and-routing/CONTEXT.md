---
type: object
cluster: C1
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: CLAUDE.md
---

# Entry and routing

The four root pointer files plus the two long-form orientation docs — everything a cold
agent or human hits before it knows anything else about this repo.

## Why this shape

**Three runtimes bootstrap from one repo and they do not agree on who you are.** Claude
Code enters through the SessionStart hook, which reads `skills/using-production-framework/`
and wraps it in a "you are the CTO" block. Gemini enters through `GEMINI.md`, which
`@`-includes `skills/using-superpowers/` instead — a different identity from the same
tree (C-5). `AGENTS.md` is a one-word file pointing at `CLAUDE.md`; `GEMINI.md` points at
neither the master nor the CTO skill (C-6). So "the entry point" is not one file, and
which one applies depends on the runtime, not on the repo.

Root `CLAUDE.md` carries a second job that explains its size: it is the contributor guard
*and* the human-readable mirror of the gate activation set. That mirror is a generated
summary, not the contract — the yaml is master. Two jobs in one file is why it runs 238
lines against the map's ~60-line pointer target.

## Shape

- `CLAUDE.md` — 238 lines. Contributor guard; THE BINDING RULE at `CLAUDE.md:21`; the
  `## Active Gates` payload spans `CLAUDE.md:167` to end, with the bypass grammar at
  `CLAUDE.md:232` and the re-run trigger at `CLAUDE.md:237`.
- `AGENTS.md` — 9 bytes, one line, whole content is the string `CLAUDE.md` (`AGENTS.md:1`).
- `GEMINI.md` — 92 bytes, two `@`-includes, both into `skills/using-superpowers/`
  (`GEMINI.md:1-2`). Neither is `CLAUDE.md`.
- `README.md` — 153 lines, human-facing orientation.
- `docs/framework-overview.md` — 532 lines; long-form explainer of plugin/skill/agent/hook
  mechanics (`docs/framework-overview.md:47`, `:55`, `:99`).
- `docs/notebook-lm-context.md` — 918 lines; derived export. Provenance (hand-maintained vs
  generated) is **unresolved** — slice-0 Q-7. No `scripts/` owner found for either doc.
- `skills/using-production-framework/SKILL.md` — 121 lines; read verbatim at
  `hooks/session-start:87` and injected inside the CTO identity block at
  `hooks/session-start:114`.

## Connected to

- **owns:** `file:CLAUDE.md` · `file:AGENTS.md` · `file:GEMINI.md` · `file:README.md` ·
  `doc:docs/framework-overview.md` · `doc:docs/notebook-lm-context.md` ·
  `skill:using-production-framework`
- **owned-by:** nothing — this is the root surface.
- **joins:** `hook:session-start` (C6) reads the bootstrap skill by hardcoded path ·
  `skill:configure-project-gates` (C7) writes the `## Active Gates` summary
  (`skills/configure-project-gates/SKILL.md:3`) · `skill:using-superpowers` (C4) is the
  only thing `GEMINI.md` loads
- **looks-like-but-is-not:** `map/CLAUDE.md` — the map's own catalog, not the repo's
  contributor guard. Same filename, opposite job. Also `templates/` stamps (C9): those are
  entry points for *consumer* projects, not for this repo.

## If you change this

- **Hits:** renaming or moving `skills/using-production-framework/SKILL.md` breaks
  `hooks/session-start:87` — the path is hardcoded, and the hook's fallback is an error
  string injected into the session. Editing `CLAUDE.md`'s PR rules or binding rule hits
  contributing humans and agents on their next read. Adding a root pointer file hits
  whichever runtime scans for it.
- **Does not hit:** **the gate set.** The obvious wrong next noun is
  `.framework-state/active-gates.yaml` — editing the `## Active Gates` prose in `CLAUDE.md`
  changes nothing at runtime, because `hooks/pre-tool-use:34` reads the yaml and never
  reads `CLAUDE.md`. Changing `GEMINI.md` also does not hit Claude Code: the two bootstraps
  are independent (C-5).

## Surfaces

| Surface | Role |
|---|---|
| `hooks/session-start` | reads `skills/using-production-framework/SKILL.md` (`:87`) |
| Claude Code runtime | reads `CLAUDE.md` as project instructions |
| Gemini CLI | reads `GEMINI.md` only (`gemini-extension.json` sets `contextFileName`) |
| `skill:configure-project-gates` | writes the `## Active Gates` summary section |
| Humans | read `README.md`, `docs/framework-overview.md` |

## See

- Source: repo root — `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `README.md`, `docs/framework-overview.md`, `docs/notebook-lm-context.md`
