---
type: process
cluster: C2
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [manifest:.claude-plugin/marketplace.json, manifest:.claude-plugin/plugin.json, the repo tree]
produces: [an installed plugin in the host; port:.codex-plugin/ - regenerated, leftover]
---

# v12 — Plugin install / host sync

> **Split universe.** The movement is `live` — the Claude Code install path is how this
> plugin is installed today. Its **Codex sync half is `leftover`** (fork-frozen at `8ee47f0`),
> as are all four port trees. Frontmatter carries the closed-set value; the halves are named
> per step below.

The repo becomes a plugin inside a host — natively for Claude Code, and by a frozen rsync
script for the Codex fork.

## Input → Movement → Output

**Input:** this repo tree plus a target host. **Movement:** for Claude Code, the host reads
`.claude-plugin/marketplace.json` and installs from `source: "./"`; for Codex,
`scripts/sync-to-codex-plugin.sh` clones a fork into a temp dir, rsyncs tracked content into
`plugins/superpowers`, commits and pushes. **Output:** a live plugin in Claude Code, and a
regenerated but unmaintained tree for the other three hosts.

## Why this shape

**The Claude Code path is a manifest and nothing else** — no build, no copy, no generated
artifact. `marketplace.json:13` points `source` at `./`, so the installed plugin is the repo,
which is why hook edits take effect without a release.

**The port path is the opposite and is now marked `leftover`.** Slice 0 recorded
`scripts/sync-to-codex-plugin.sh` as live-with-a-leftover-output-tree; git says otherwise —
the script's last commit is `8ee47f0`, the fork commit of 2026-04-30, the same commit that
last touched `.codex/`, `.codex-plugin/`, `.cursor-plugin/` and `.opencode/`. The whole Codex
sync path is fork-frozen together. **The census row was corrected on 2026-08-16**; this card
records the correction and closes slice-0 Q-9.

The script still carries its Superpowers provenance in the open: it syncs to
`prime-radiant-inc/openai-codex-plugins` (`:34`) under `plugins/superpowers` (`:36`), names
neither of which was renamed at the fork.

## Steps

1. **Claude Code.** The host reads `.claude-plugin/marketplace.json` — one plugin entry
   (`:8-19`), version `2.8.0` (`:12`), `source: "./"` (`:13`) — alongside
   `.claude-plugin/plugin.json`. Hooks wire themselves through `hooks/hooks.json`; see
   [v01](v01-bootstrap-injection.md).
2. **Codex sync, leftover.** Run `scripts/sync-to-codex-plugin.sh`, which requires bash,
   rsync, git, an authenticated `gh` and python3 (`:26`, checked at `:164`).
3. It clones `prime-radiant-inc/openai-codex-plugins` (`:34`) fresh into a temp dir, or uses
   `--local PATH` against an existing checkout (`:18`).
4. It rsyncs tracked plugin content — including the committed `.codex-plugin/` files and
   `assets/` — into `plugins/superpowers` (`:5-7`, `:36`), applying an anchored exclude list
   (`:44`, rationale `:42`).
5. Flags: `-n` dry run, `-y` skip confirm, `--base BRANCH`, `--bootstrap` to create the
   plugin dir (`:15-20`).
6. **The other ports are manifests only.** `.codex/INSTALL.md`, `.opencode/INSTALL.md` and
   `.opencode/plugins/` are instructions and stubs; `.cursor-plugin/plugin.json` and
   `.codex-plugin/plugin.json` are version-carriers bumped by
   [v10](v10-release-version-bump.md) (`.version-bump.json:5-6`) and verified by nothing.

## If you change this

- **Hits:** changing `marketplace.json:13`'s `source` changes what a marketplace install
  pulls. Changing the version at `:12` without `.claude-plugin/plugin.json` fails CI
  (`.github/workflows/ci.yml:40-45`). Adding a top-level folder hits the sync script's exclude
  list at `:44` — anything not excluded is rsynced into the fork.
- **Does not hit:** **`hooks/hooks.json` and the enforcement surface.** That is the obvious
  wrong next noun — installing or syncing does not rewire a single event. And a Cursor install
  does not get this repo's gates whatever the sync copies: `hooks/hooks-cursor.json` wires
  exactly one event, `sessionStart`, against the six in `hooks/hooks.json` (collision C-8), so
  five of the six movements in this shelf have no Cursor equivalent.

## Surfaces

| Surface | Role |
|---|---|
| Claude Code | reads `.claude-plugin/`; installs the repo in place |
| Humans | the only runner of the sync script |
| `prime-radiant-inc/openai-codex-plugins` | external fork target, unverified since 2026-04-30 |
| `.version-bump.json` (C2) | keeps port manifest versions moving after the ports froze |
| Cursor / OpenCode / Gemini | partial hosts; see C-5 and C-8 |

## See

- Objects: [plugin-packaging-and-ports (C2)](../objects/plugin-packaging-and-ports/CONTEXT.md) ·
  [scripts-and-ci (C10)](../objects/scripts-and-ci/CONTEXT.md) ·
  [hooks-runtime (C6)](../objects/hooks-runtime/CONTEXT.md) ·
  [entry-and-routing (C1)](../objects/entry-and-routing/CONTEXT.md)
- Source: `.claude-plugin/marketplace.json`, `scripts/sync-to-codex-plugin.sh` (430 lines,
  last touched `8ee47f0`)
