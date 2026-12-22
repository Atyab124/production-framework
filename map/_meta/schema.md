# Schema — closed node types

Three node types. **Closed set.** A new type is a schema change, proposed and approved
before any file uses it — not invented inside a card. Anything that does not fit one of
these three does not belong in `map/`.

## Node types

### 1. `cluster-card`

**Lives at** `objects/<cluster>/<name>.md`. **Instantiated from** `_templates/object.md`.
One card per noun-type an editor asks about, clustered by how the question is asked, not
by folder layout. Required sections, in order:

1. One sentence — product name and file/type name where they differ
2. Why this shape — the load-bearing why, not a field tour
3. Shape — keys, constraints, or owning files, each with a `path` or `path:line` citation
4. Connected to — owns / owned-by / joins / looks-like-but-is-not
5. If you change this — **Hits** / **Does not hit**, first-order only
6. Surfaces — who reads and writes it (hooks, agents, CI, humans, none)
7. See — the source file; at most one as-built page

`Does not hit` must name the obvious next noun that is the *wrong* one. An empty
`Does not hit` fails review.

### 2. `noun-stub`

**Lives at** `objects/_index.md`, one line, no body. The complete census. Format:

```
- <noun-id> — cluster: C<N> — <universe>[ · <marks>] — status: <status>
```

`noun-id` is `<kind>:<name>` (`skill:cto-mode`, `gate:worktree-preflight`, `agent:qa`).
A stub is promoted to a `cluster-card` when an editor needs more than its name and home;
the stub line stays and its `status` tracks the card.

### 3. `process-card`

**Lives at** `processes/<verb>.md`. **Instantiated from** `_templates/process.md`.
Input -> Movement -> Output; numbered steps with citations; `consumes` / `produces` as
links to cluster cards; Hits / Does not hit. Only movements that actually run or are
actually followed — a verb with no owning file in the subject tree is not a process card.

`processes/` does not exist yet and must not be created empty.

## Status vocabulary

Closed set of three. Applies to `cluster-card` and `noun-stub` alike.

| Status | Means | Required to claim it |
|---|---|---|
| `stub` | Named and homed. No body written, nothing verified. | Nothing. This is the honest default. |
| `verified` | The card's claims were checked against the subject tree. | **All three:** a verification date, the commit SHA (or branch) checked against, and at least one `path` or `path:line` citation per load-bearing claim. |
| `stale` | Was verified; the subject tree has since moved, or the date is old enough to distrust. | The prior verification date, so a reader can judge the drift. |

`verified` without a date, without a commit, or without citations is the failure this
vocabulary exists to prevent. A confident wrong date is worse than `stub`.

`stale` is an allowed resting state. Downgrading a card to `stale` is a correct action,
not a defect — leave it `stale` rather than re-asserting an unchecked `verified`.

## Frontmatter

Every `cluster-card` and `process-card` carries:

```yaml
---
type: cluster-card | process-card
cluster: C1..C15
universe: live | leftover | ghost | ghost-here/live-downstream
status: stub | verified | stale
verified_at: YYYY-MM-DD    # required when status is verified or stale
verified_against: <commit SHA>   # required when status is verified
---
```

Fields are the queryable layer (invariant 8). Omit `verified_at` and `verified_against`
on a `stub`; do not write placeholder values.

## Reconciliation with the shipped templates

`_templates/object.md` and `_templates/process.md` are copied verbatim from the
icm-architect assets and must not be hand-edited. Their frontmatter uses the shipped
generic names, which differ from this map's node-type names:

| Template ships | This map calls it | Where |
|---|---|---|
| `type: object` | `cluster-card` | `objects/<cluster>/` |
| `type: process` | `process-card` | `processes/` (slice 3) |
| (no template) | `noun-stub` | one line in `objects/_index.md` |

**Rule:** keep the shipped `type:` value as-is when instantiating a card; the node type is
determined by which folder the card lives in, not by the frontmatter string. Do not "fix"
a template to match this table — the divergence is recorded here so it stays one fact with
one home, rather than a schema quietly mandating names the files never use.

`_templates/process.md` also ships without `cluster:` and `universe:` keys. Add them when
slice 3 instantiates a process card; do not pre-edit the template.

## Universe addendum (D-4 ruling, 2026-08-16)

`ghost-here/live-downstream` — named or wired by live code in THIS repo but instantiated only in consumer projects (e.g. the pattern propose→ratify chain, docs/STACK-PATTERNS.md, docs/specs/). Do not implement against it here; do not delete it as dead — it is the consumer-kit boundary stage 3 builds on. Widened from the original closed set by user ruling D-4 (see map/_meta/verification-2026-08-16.md).
