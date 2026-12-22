# objects/ — the noun shelf

**Reads:** the cluster named by [../CLAUDE.md](../CLAUDE.md), or a line in
[_index.md](_index.md). **Does:** answers *what is X* and *what else moves if I change X*
for one noun. **Writes:** nothing outside this folder. **Human checks:** that every card
marked `verified` carries a date, a commit, and citations into the subject tree.

## What is here

[_index.md](_index.md) — the **complete noun census**, every durable noun in the subject
tree on one line with its cluster and universe — plus the fifteen cluster folders,
`objects/<cluster>/`, one per row of the catalog routing table. No noun is discovered
later: promotion turns a stub into a card, it never adds a noun. Cards are instantiated by
copying [../_templates/object.md](../_templates/object.md) — never authored from a blank
page (invariant 10).

**11 full-card clusters** — the ones an editor changes:

C1 `entry-and-routing` · C2 `plugin-packaging-and-ports` · C3 `skills-pf-core` ·
C5 `agents` · C6 `hooks-runtime` · C7 `gates` · C8 `framework-state` ·
C9 `templates-and-onboarding` · C10 `scripts-and-ci` · C12 `feedback-flywheel` ·
C13 `research-library` (one card only, for the binding citation manifest)

**4 stub-only clusters** — accumulating record shelves where the census plus the shelf's
own filenames already answer *what is X*:

C4 `skills-sp-inherited` (**10 of the 14 twins `leftover`, 4 `live` post-fork** — the split
is named on the card) · C11 `tests-and-evals` (48 of 52 test files are fork-frozen) ·
C14 `decision-records` · C15 `working-docs`. C13 is stub-only for its other 64 documents.

A stub-only cluster still gets a folder with a one-screen `CONTEXT.md` naming the shelf,
its universe, and why no cards. It does not get empty card files.

## Rules for a card

- **Cite, do not copy.** The subject tree owns every fact. A card that reproduces a hook's
  logic or a gate's message body has become a second spec — point at `path:line` instead.
- **First-order waterfalls only.** `If you change this` names what the change hits
  directly. Second-order effects belong in slice 4's `effects/CONTEXT.md`, not in a card.
- **`Does not hit` is required.** Name the obvious next noun that is the *wrong* one. This
  is the section that saves a session; an empty one fails review.
- **`verified` needs date + commit + citations.** See [../_meta/schema.md](../_meta/schema.md).
  `stub` is the honest default and `stale` is an allowed resting state.
- **Cluster by how an editor asks**, not by folder layout. C7 `gates` spans
  `docs/catalog/`, `.framework-state/`, root `CLAUDE.md`, and a skill folder because
  "change a gate" touches all four.

## Reading discipline

Open the catalog, then one card. Do not read the shelf. If a question needs three or more
cards, that is a signal the clustering is wrong — report it rather than reading wider.

## Counts drift

Shelf counts in [_index.md](_index.md) are a snapshot taken 2026-08-16 against commit
`f6866c6`. `docs/research/`, `docs/plans/`, `docs/audits/` and the gitignored
`.framework-state/` runtime logs accumulate every cycle. A count that no longer matches is
expected drift, not a defect — the shelf entry, not the count, is the durable noun.
