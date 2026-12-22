---
type: process
cluster: C10
universe: live
status: verified
verified_at: 2026-08-16
verified_against: f6866c6
consumes: [file:.version-bump.json, doc:docs/release-discipline.md, file:CLAUDE.md - Versioning]
produces: [manifest:.claude-plugin/plugin.json, manifest:.claude-plugin/marketplace.json, file:package.json, file:gemini-extension.json, port plugin.json x2, RELEASE-NOTES.md - by hand]
---

# v10 — Release / version bump

One command moves the version string in six declared files, and CI refuses the push if two
of them disagree.

## Input → Movement → Output

**Input:** a human decision that a change set is a patch, minor or major, plus the manifest
of files that carry a version. **Movement:** `scripts/bump-version.sh` reads
`.version-bump.json`, writes the new value into each declared field, and audits the tree for
version strings nobody declared. **Output:** six updated manifests, a hand-written
RELEASE-NOTES entry, and a CI parity check that gates the push.

## Why this shape

**The bump is declarative because the failure it prevents is a forgotten file.** The script
holds no list of its own; `.version-bump.json:2-9` is the list, so adding a seventh manifest
is a data edit, not a code edit. The `audit` subcommand exists for the inverse failure — a
version string in the tree that nobody declared — and it reports rather than writes
(`scripts/bump-version.sh:161`).

CI then re-checks only the pair that would break an install: `plugin.json` against
`marketplace.json` (`.github/workflows/ci.yml:40-45`). **Two declared files are outside that
check** — `.cursor-plugin/plugin.json` and `.codex-plugin/plugin.json`
(`.version-bump.json:5-6`) — so a drifted port version passes CI. Both port trees are
`leftover`, which is why the gap has stayed cheap.

## Steps

1. Classify the change: patch for docs and formatting, minor for a new skill, agent, template
   section or structural check, major for a hook-contract or dispatch-shape change — root
   `CLAUDE.md`, `## Versioning`. Release types also at `docs/release-discipline.md:14`.
2. Walk the pre-release gates in `docs/release-discipline.md:24`.
3. Run `scripts/bump-version.sh`, which locates `.version-bump.json` at the repo root and
   exits if it is absent (`scripts/bump-version.sh:15-18`).
4. `cmd_check` (`:56`) reports the current declared versions; `cmd_bump` (`:166`) writes the
   new one into every declared `path` + `field` pair (`:45`, `.version-bump.json:2-9`).
5. `cmd_audit` (`:94`) scans for undeclared version strings, honouring the exclude list
   (`:50`, `.version-bump.json:11-18`), and tells the human to add them rather than editing
   them (`:161`).
6. Append the release entry to `RELEASE-NOTES.md` **by hand** — it is on the audit exclude
   list (`.version-bump.json:13`) and no script writes it.
7. Log findings per `docs/release-discipline.md:63`.
8. Push. CI extracts both version strings and asserts equality; a mismatch fails the job
   (`.github/workflows/ci.yml:42-45`). See [v11](v11-ci-verification.md).

## If you change this

- **Hits:** adding a row to `.version-bump.json:2-9` puts a new file under the bump with no
  script change. Changing `.claude-plugin/marketplace.json:12` without
  `.claude-plugin/plugin.json` fails CI on the next push. Changing the `source: "./"` at
  `marketplace.json:13` changes what a marketplace install actually pulls — see
  [v12](v12-plugin-install-host-sync.md).
- **Does not hit:** **`RELEASE-NOTES.md`.** That is the obvious wrong next noun — a version
  bump does not write it, does not read it, and explicitly excludes it from the audit
  (`.version-bump.json:13`). A bumped version with no notes entry is a silent, passing state.
  Nor does bumping hit the two port manifests' correctness: they are written, but nothing
  verifies them.

## Surfaces

| Surface | Role |
|---|---|
| Humans | classify the release; run the script; write RELEASE-NOTES |
| `.version-bump.json` (C2) | the declarative file list — the real contract |
| `.github/workflows/ci.yml` | parity check on 2 of the 6 declared files |
| `docs/release-discipline.md` (C10) | release types, pre-release gates, findings log |
| Port manifests (C2) | bumped, never verified |

## See

- Objects: [scripts-and-ci (C10)](../objects/scripts-and-ci/CONTEXT.md) ·
  [plugin-packaging-and-ports (C2)](../objects/plugin-packaging-and-ports/CONTEXT.md) ·
  [entry-and-routing (C1)](../objects/entry-and-routing/CONTEXT.md)
- Source: `scripts/bump-version.sh` (220 lines), `.version-bump.json`,
  `docs/release-discipline.md` (85 lines)
