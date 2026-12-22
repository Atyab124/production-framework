---
type: object
cluster: C2
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
entity: .claude-plugin/plugin.json
---

# Plugin packaging and ports

The install manifests — one live pair for Claude Code, four frozen ports for Codex, Cursor,
OpenCode and Gemini — plus the licence, the version-bump manifest and the Windows note.

## Why this shape

**Only the Claude Code pair was ever re-versioned after the fork; every other manifest
still declares itself Superpowers 5.0.7.** `.claude-plugin/plugin.json:4` and
`.claude-plugin/marketplace.json` both say `production-framework` / `2.8.0`. `package.json`
says `"name": "superpowers"`, `"version": "5.0.7"`; `gemini-extension.json` says the same;
`.codex-plugin/plugin.json:2-3` and `.cursor-plugin/plugin.json:2,:5` say the same. All
four were last touched by the fork commit `8ee47f0` (2026-04-30) and never since.

That drift is invisible to CI by construction: the parity step at
`.github/workflows/ci.yml:40-45` compares `plugin.json` against `marketplace.json` and
nothing else, while `.version-bump.json` declares **six** version-carrying files. The
manifest of record and the check of record disagree about how many files exist. Read the
ports as fork residue with a live bumper pointed at them, not as supported targets.

## Shape

- `.claude-plugin/plugin.json` — v2.8.0; name `production-framework`; `credits.based_on`
  preserves the SP 5.0.7 attribution.
- `.claude-plugin/marketplace.json` — v2.8.0 at `plugins.0.version`; the only file CI
  compares against plugin.json.
- `.version-bump.json` — 6 declared targets: `package.json`, both `.claude-plugin/` files,
  `.cursor-plugin/plugin.json`, `.codex-plugin/plugin.json`, `gemini-extension.json`.
- `package.json` — 116 B; `"main": ".opencode/plugins/superpowers.js"`, i.e. the npm entry
  points into a leftover port tree.
- `gemini-extension.json` — 187 B; `contextFileName: GEMINI.md` — this is what makes the
  C-5 bootstrap split real.
- Ports, all fork-frozen at `8ee47f0`: `.codex/INSTALL.md` · `.codex-plugin/plugin.json` ·
  `.cursor-plugin/plugin.json` · `.opencode/INSTALL.md` + `.opencode/plugins/superpowers.js`.
- `docs/README.codex.md`, `docs/README.opencode.md` — the port install prose.
- `docs/windows/polyglot-hooks.md` — the note paired with `hooks/run-hook.cmd` (C6).
- `LICENSE` (MIT, Jesse Vincent), `CODE_OF_CONDUCT.md`, `assets/` (2 files, fork-frozen).

## Connected to

- **owns:** `manifest:.claude-plugin/plugin.json` · `manifest:.claude-plugin/marketplace.json` ·
  `file:package.json` · `file:gemini-extension.json` · `file:.version-bump.json` ·
  `port:.codex/` · `port:.codex-plugin/` · `port:.cursor-plugin/` · `port:.opencode/` ·
  `file:LICENSE` · `file:CODE_OF_CONDUCT.md` · `doc:docs/README.codex.md` ·
  `doc:docs/README.opencode.md` · `shelf:docs/windows` · `shelf:assets/`
- **owned-by:** nothing — packaging is the outermost layer.
- **joins:** `script:bump-version.sh` (C10) reads `.version-bump.json` ·
  `shelf:.github/` (C10) runs the parity check · `helper:run-hook.cmd` (C6) is what
  `docs/windows/` documents · `file:GEMINI.md` (C1) is named by `gemini-extension.json`
- **looks-like-but-is-not:** `hooks/hooks.json` is the *wiring* manifest, not a packaging
  manifest — it lives in C6 and CI never version-checks it. And `docs/superpowers/` (C15)
  is not a vendored SP copy (C-14).

## If you change this

- **Hits:** bumping the version hits `.github/workflows/ci.yml:40-45` immediately — if you
  bump one of the pair and not the other, CI fails on the next push. Editing
  `.version-bump.json` hits `scripts/bump-version.sh`, its only reader. Renaming
  `GEMINI.md` hits `gemini-extension.json`'s `contextFileName`.
- **Does not hit:** **runtime behaviour.** The obvious wrong next noun is `hooks/hooks.json`
  — plugin version has no effect on which hooks fire; wiring is independent of packaging.
  Bumping the version also does not hit the four ports in practice, even though
  `.version-bump.json` lists them: they have sat at 5.0.7 since the fork commit, and
  nothing in CI notices.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code installer | reads `.claude-plugin/plugin.json` + `marketplace.json` |
| `.github/workflows/ci.yml` | reads both `.claude-plugin/` files (parity only) |
| `scripts/bump-version.sh` | reads `.version-bump.json`, writes the 6 targets |
| Gemini CLI | reads `gemini-extension.json` |
| Humans | read `LICENSE`, `docs/README.{codex,opencode}.md`, `docs/windows/` |

## Open discrepancy

The census marks `script:sync-to-codex-plugin.sh` **live**; `git log -1` puts its last
touch at the fork commit `8ee47f0` (2026-04-30), the same test that marks the ports
`leftover`. Left as `stub` in `_index.md` pending a ruling rather than flipped either way.

## See

- Source: `.claude-plugin/`, `.version-bump.json`, `package.json`, `gemini-extension.json`, `.codex*/`, `.cursor-plugin/`, `.opencode/`
