# Leg (a) re-scoped — agent-config overlay conventions as a pull-in scaffold

**Follow-up to:** `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md` (leg (a) scored **2 of 6 — WEAK**)
**Dispatched:** 2026-08-16 | **Researcher** | Research cycle, single-leg re-test
**Scope:** leg (a) ONLY. Legs (b) and (c) are not re-tested and their parent verdicts stand.

---

## Verdict (read this first)

> **Does leg (a) now clear the N>=3 binding floor? YES.**

| Measure | Count | Consensus strength |
|---|---|---|
| Lenses shipping an agent-config overlay at a conventional repo path, plain-markdown, version-controlled | **6 of 6** | Unanimous |
| Lenses where that overlay is verified **at a primary source** to work greenfield **and** brownfield | **4 of 6** — AGENTS.md, Claude Code, Cursor, GitHub Copilot | **CLEARS N>=3** |
| Lenses with a shipped, documented **brownfield onboarding mechanism** (init / generate / import) verified at primary | **4 of 6** — same four | **CLEARS N>=3** |
| Lenses partial on evidence (path + format confirmed; brownfield tooling only WebSearch-attested) | 2 of 6 — Windsurf, Cline | Disclosed, **not load-bearing** |
| Lenses contradicting the pattern | **0 of 6** | — |

**The verdict does not depend on the two weak lenses.** Discard Windsurf and Cline entirely and the count is still 4 primary-verified exemplars, one above the floor. Leg (a), re-scoped to agent-config overlays, moves from **WEAK (2/6)** to **SUPPORTED (4/6 primary, 6/6 uncontradicted)**.

**Strongest lens: Claude Code.** It is the only one in the roster that ships all three brownfield affordances at once — a codebase-scanning generator, a non-destructive policy when the file already exists, and a cross-vendor importer that ingests *five other vendors'* overlay formats.

**The honest caveat that keeps this from being a bigger win.** These are **instruction** overlays, not **process-state** overlays. Their brownfield tooling generates *conventions discovered from code* — build commands, test commands, style rules. Not one of the six generates or carries *process/cycle state*. So this result strengthens leg (a) in isolation; it does **not** revive the parent doc's conjunction (a AND b AND c). See Implications.

---

## What is being re-tested, and why the re-scope is legitimate

The parent doc excluded this entire class, with the stated reason (parent doc line 49, verbatim):

> "IDE rule-file conventions with no process/state layer (`.cursorrules`, `.windsurfrules`, `.clinerules` standalone) | Meet (a) but carry *instructions* only, not process/cycle state. They would inflate the (a) count without informing (b) or (c). Noted as adjacent, not counted."

Two things follow, and they point in opposite directions:

1. **The exclusion was correct for a conjunction question.** The parent asked (a AND b AND c) of every lens; admitting instruction-only overlays would have inflated the (a) column with lenses structurally incapable of (b) or (c). The parent's own words concede the class "**Meet (a)**".
2. **The exclusion is not valid for an isolated leg-(a) question.** The parent doc's own recommendation says so (line 365, verbatim):

> "because (a) sits at 2 of 6, the CTO should either accept it as a documented deviation on the strength of the BMAD/Anthropic mechanism agreement, or authorize a narrow follow-up dispatch re-scoped to pull-in agent-config overlays (`.cursor/rules/`, `AGENTS.md`, `.github/copilot-instructions.md`, `.windsurf/rules/`) which would very likely clear N>=3 on the overlay shape alone."

This dispatch is that authorized follow-up. It tests the overlay **shape and adoption mechanism** only. It deliberately does not re-open (b) or (c).

**Prediction check.** The parent doc predicted the re-scope "would very likely clear N>=3." It does. Recording that the hypothesis was stated before the evidence was gathered, per no-opinion-first discipline — but note the prediction came from a prior researcher, not from this one, and the search below was run against all six named lenses without pre-selecting for confirming ones. Two lenses (Windsurf, Cline) returned weaker evidence than predicted and are reported as such rather than rounded up.

---

## Eligibility criteria (PRISMA-style)

**Included** — a lens qualifies if it is a named, shipped, publicly documented convention that:

1. Defines a **conventional, tool-discovered path** inside the consumer repo where agent-consumable context lives (not a config in the tool's own install directory), AND
2. Is **project-agnostic** — the same convention applies across arbitrary repos, not a bespoke single-app setup, AND
3. Is documented in a **primary source**: official vendor docs, the standard's own site, or the maintaining org's repo.

**Scored on two sub-axes, separately** (this is the discipline that produced the honest 4-vs-6 split):

- **(a-green) Greenfield** — can be dropped in before code exists.
- **(a-brown) Brownfield** — can be adopted into a repo that already has code, *and* the vendor ships or documents a mechanism for doing so (init / generate / import / migrate commands count; so does documented reading of a pre-existing competitor file).

**Scoring rubric:**

- **FULL** — primary source states the mechanism explicitly.
- **PARTIAL** — mechanism is attested only by WebSearch synthesis of a canonical URL, or by a third-party primary source rather than the vendor's own doc.
- **NONE** — no evidence found, or the source disclaims it.

**Excluded categories and why:**

| Excluded | Reason |
|---|---|
| Process/state frameworks re-tested by the parent doc (ICM, MetaGPT, CrewAI, BMAD, Manus) | Already scored in the parent. Re-counting them here would double-count the same evidence into the same leg. |
| Aggregator/SEO explainers, "awesome-*" list wikis, Medium walkthroughs, DeepWiki | Tertiary per source-quality heuristic. Used for canonical-URL discovery **only**; never cited as evidence. Two appeared in search results and were discarded on sight. |
| Vendor marketing pages without a stated file path | Fail criterion 1 — no positional claim to verify. |
| Rule *content* libraries (community rule collections) | The collection is not the convention. One (`cline/clinerules`) was used narrowly, and only to confirm path + format, tagged accordingly. |

---

## Search strategy (PRISMA-style)

Budget: **15 of 15 calls used** — at the ceiling, stopped as required rather than continuing.

| Round | Rationale | Calls | Outcome |
|---|---|---|---|
| 1 | Straight to primary sources. All six canonical doc URLs were known or strongly inferable, so the usual broad-landscape round was skipped as waste. | 6 parallel WebFetch | **3 hit** (Cursor, Copilot, Claude Code), **3 DNS-failed** (`agents.md` timeout, `docs.cline.bot` timeout, `docs.windsurf.com` NXDOMAIN) |
| 2 | Route around the three failures: raw GitHub for the standard, WebSearch to discover live canonical URLs for the two vendor doc sites, `gh` for repo paths | 1 WebFetch + 2 WebSearch + 1 Bash | raw README thin; canonical URLs discovered for Windsurf + Cline; **`gh` not installed on this machine** (tool-precedence fallback to WebFetch forced) |
| 3 | Retry the standard's site (transient DNS suspected); fetch vendor blog + vendor university page for the two remaining lenses | 3 parallel WebFetch | **agents.md succeeded on retry** (strongest single result); `cline.bot` NXDOMAIN; `windsurf.com` **308 cross-host redirect** to `devin.ai` |
| 4 | Follow the redirect; try the Cline org repo as a primary fallback | 2 parallel WebFetch | redirect target returned **HTTP 429**; Cline org repo confirmed path + format only |

**Stop condition met:** 4 lenses FULL at primary source (one above the N>=3 floor) at the call ceiling. Per the Anthropic budget rule, searching stopped rather than "scouring the web endlessly."

---

## Frameworks compared

| # | Lens | Source tier | URL | last_verified | verification_method |
|---|---|---|---|---|---|
| 1 | **AGENTS.md open standard** | Primary — the standard's own site | https://agents.md/ | 2026-08-16 | WebFetch (succeeded on round-3 retry after a round-1 DNS timeout) |
| 2 | **Anthropic Claude Code** | Primary — official docs, **full page markdown retrieved** | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page raw markdown returned (highest confidence in roster) |
| 3 | **Cursor** | Primary — official docs | https://cursor.com/docs/context/rules | 2026-08-16 | WebFetch, extraction-with-quotes against canonical URL |
| 4 | **GitHub Copilot** | Primary — official docs | https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions | 2026-08-16 | WebFetch, extraction-with-quotes against canonical URL |
| 5 | **Windsurf** (now Devin Desktop) | **Partial** — vendor domain unreachable | https://docs.windsurf.com/windsurf/cascade/memories (NXDOMAIN); https://windsurf.com/university/general-education/creating-modifying-rules (308 -> devin.ai, HTTP 429) | 2026-08-16 | **(via WebSearch synthesis of canonical URL)** + independent primary cross-attestation from lens 2 |
| 6 | **Cline** | **Partial** — vendor domain unreachable | https://docs.cline.bot/customization/cline-rules (DNS timeout); https://cline.bot/blog/clinerules-... (NXDOMAIN) | 2026-08-16 | **(via WebSearch synthesis of canonical URL)** + primary path/format from `github.com/cline/clinerules` + cross-attestation from lens 2 |

**Roster completeness:** all 6 dispatch-named lenses were searched. **Zero lenses dropped for irrelevance**; 2 downgraded to PARTIAL for evidence access, documented above and in Methodology.

---

## Comparison axes

| Axis | AGENTS.md | Claude Code | Cursor | GitHub Copilot | Windsurf | Cline |
|---|---|---|---|---|---|---|
| **Overlay location** | `AGENTS.md` at repo root | `./CLAUDE.md` or `./.claude/CLAUDE.md`; `.claude/rules/*.md` | `.cursor/rules/*.mdc` | `.github/copilot-instructions.md`; `.github/instructions/NAME.instructions.md` | `.windsurf/rules/` (legacy `.windsurfrules` root file still read; `.devin/rules/` preferred post-rebrand) | `.clinerules` file or `.clinerules/` folder at project root |
| **File format** | Markdown | Markdown; optional YAML frontmatter (`paths:`) on rules | `.mdc`, frontmatter `alwaysApply` / `description` / `globs` | Markdown; frontmatter `applyTo` glob on scoped files | Markdown, activation modes | Markdown (`.md`), also `.txt`, combined |
| **Scoping mechanism** | Nearest-file-wins in directory tree | Directory-tree walk + `paths:` glob frontmatter | Nested dirs + `globs` frontmatter | `applyTo` glob + nearest `AGENTS.md` wins | Per-workspace vs global | Workspace overrides global |
| **(a-green) Greenfield** | Yes — **structural** | Yes — **structural** | Yes — **structural** | Yes — **structural** | Yes — **structural** | Yes — **structural** |
| **(a-brown) Brownfield mechanism** | **FULL** — documented rename + symlink migration of existing files; 60k+ existing projects | **FULL** — `/init` scans the codebase; non-destructive if file exists; `/import` ingests 5 rival formats | **FULL** — `/create-rule` generates the file; reads pre-existing root `AGENTS.md` | **FULL** — Copilot writes the instructions itself and opens a **draft PR** against the repo | **PARTIAL** — legacy-file fallback reading implies adoption path; generation unverified at primary | **PARTIAL** — clone-and-inherit team story; `/newrule` unverified at primary |
| **Version-controlled / team-shared** | Implied by repo-root placement (not stated verbatim on the site) | **Stated** — "shared with your team through version control" | **Stated** — "version-controlled" | Implied by `.github/` placement + PR-based authoring | Repo-scoped (WebSearch) | Committed to git (WebSearch) |
| **Cross-vendor interop** | Is the interop target | Reads Cursor + Copilot rules at `/init`; AGENTS.md via `@import`/symlink, **not natively** | Accepts `AGENTS.md` as an alternative | Accepts `AGENTS.md`, `CLAUDE.md`, `GEMINI.md` | Read by Claude Code `/init` under a flag | Read by Claude Code `/init` under a flag |
| **Size discipline stated** | n/a — no limit published on the site | Yes — "target under 200 lines"; 200-line/25KB hard limit on the memory index | n/a — not stated in the fetched page | n/a — not stated in the fetched page | Yes — 12,000 char total / 6,000 global (WebSearch) | n/a — not stated in accessible sources |
| **Carries process/cycle state (leg b)** | **No** | **No** (CLAUDE.md is instructions; auto-memory is machine-local) | **No** | **No** | **No** | **No** |
| **Evidence tier** | Primary | Primary (full page) | Primary | Primary | **Tagged partial** | **Tagged partial** |

**On the "structural" greenfield verdict — an honest qualification.** No lens documents greenfield as a named scenario. The verdict is FULL for all six because the overlay is a static markdown file at a fixed path with no dependency on existing code; there is nothing to fail. This is a *structural* pass, not a *documented* one, and it is recorded that way rather than dressed up as vendor support. The discriminating axis in this study is brownfield, not greenfield.

---

## Per-lens findings

### 1. AGENTS.md open standard — the interop target

**URL:** https://agents.md/ | **last_verified:** 2026-08-16 | **method:** WebFetch (round-3 retry; round-1 attempt DNS-timed-out)

What it is, verbatim:

> "A simple, open format for guiding coding agents"

> "Think of AGENTS.md as a README for agents: a dedicated, predictable place to provide the context and instructions to help AI coding agents work on your project."

**Overlay location**, verbatim:

> "Create an AGENTS.md file at the root of the repository."

**Greenfield:** structural — a root markdown file has no dependency on existing code.

**Brownfield — FULL.** The site documents a migration path for repos that already carry agent instructions in other filenames:

> "Rename existing files to AGENTS.md and create symbolic links for backward compatibility."

And the adoption number is itself brownfield evidence, since 60k existing repos did not adopt greenfield:

> "used by over 60k open-source projects"

**Monorepo / nested adoption**, verbatim:

> "Place another AGENTS.md inside each package. Agents automatically read the nearest file in the directory tree, so the closest one takes precedence."

**Vendor-neutrality and governance**, verbatim:

> "Rather than introducing another proprietary file, we chose a name and format that could work for anyone"

> "AGENTS.md is now stewarded by the Agentic AI Foundation under the Linux Foundation."

The site lists 25+ supporting agents including OpenAI Codex, Google Jules, Cursor, VS Code, GitHub Copilot, and Devin, summarized on the page as:

> "One AGENTS.md works across many agents."

**Verdict: FULL on both sub-axes.** This is the only lens in the roster that is a *standard* rather than a product, and the only one under neutral foundation governance.

---

### 2. Anthropic Claude Code — the strongest brownfield story

**URL:** https://code.claude.com/docs/en/memory | **last_verified:** 2026-08-16 | **method:** WebFetch, **full page markdown retrieved** — quotes below are verbatim from the raw page, the highest-confidence citations in this study

**Overlay location**, verbatim from the location table:

> "**Project instructions** | `./CLAUDE.md` or `./.claude/CLAUDE.md` | Team-shared instructions for the project | Project architecture, coding standards, common workflows | Team members via source control"

**Version-controlled and team-shared**, verbatim:

> "These instructions are shared with your team through version control, so focus on project-level standards rather than personal preferences."

**Structured overlay directory**, verbatim:

> "For larger projects, you can organize instructions into multiple files using the `.claude/rules/` directory. This keeps instructions modular and easier for teams to maintain."

**Brownfield mechanism 1 — codebase-scanning generator, non-destructive on existing files**, verbatim:

> "Run `/init` to generate a starting CLAUDE.md automatically. Claude analyzes your codebase and creates a file with build commands, test instructions, and project conventions it discovers. If a CLAUDE.md already exists, `/init` suggests improvements rather than overwriting it."

That second sentence is the single most transferable line in this study: an overlay installer that **degrades to advisory when it finds an existing file** rather than clobbering it.

**Brownfield mechanism 2 — cross-vendor ingestion**, verbatim:

> "Running [`/init`] reads Cursor rules, in `.cursor/rules/` or `.cursorrules`, and Copilot rules, in `.github/copilot-instructions.md`, and incorporates the relevant parts into the generated `CLAUDE.md`. With `CLAUDE_CODE_NEW_INIT=1` set, `/init` also reads `AGENTS.md`, `.devin/rules/`, `.windsurf/rules/` or `.windsurfrules`, and `.clinerules`."

**This sentence independently attests the repo path of all five other lenses in this roster** from a primary source that is not any of their vendors. It is the corroboration that keeps Windsurf and Cline from being unevidenced.

**Brownfield mechanism 3 — a full config importer**, verbatim:

> "You can also run [`/import`] to bring a supported coding agent's configuration into Claude Code, which appends a one-time copy of instruction files such as `AGENTS.md` to the matching `CLAUDE.md` and carries over MCP servers, commands, subagents, and skills."

**Brownfield mechanism 4 — an interactive multi-phase onboarding flow**, verbatim:

> "Set `CLAUDE_CODE_NEW_INIT=1` to enable an interactive multi-phase flow. `/init` asks which artifacts to set up: CLAUDE.md files, skills, and hooks. It then explores your codebase with a subagent, fills in gaps via follow-up questions, and presents a reviewable proposal before writing any files."

**The interop deviation — reported because it cuts against a clean standard story**, verbatim:

> "Claude Code reads `CLAUDE.md`, not `AGENTS.md`. If your repository already uses `AGENTS.md` for other coding agents, create a `CLAUDE.md` that imports it so both tools read the same instructions without duplicating them."

So the roster's largest agent vendor does **not** natively read the open standard; interop is achieved by `@AGENTS.md` import or symlink. Anyone claiming "AGENTS.md is universal" is overclaiming.

**The enforcement constraint — carried forward from the parent doc and re-confirmed on this fetch**, verbatim:

> "Settings rules are enforced by the client regardless of what Claude decides to do. CLAUDE.md instructions shape Claude's behavior but are not a hard enforcement layer."

**Verdict: FULL on both sub-axes, strongest lens in the roster.**

---

### 3. Cursor — `.cursor/rules`

**URL:** https://cursor.com/docs/context/rules | **last_verified:** 2026-08-16 | **method:** WebFetch, extraction-with-quotes against canonical URL

**Overlay location + version control**, verbatim:

> "Project rules live in `.cursor/rules` as `.mdc` files and are version-controlled."

**File format**, verbatim:

> "Each rule is an `.mdc` file that you can name anything you want. Project rules must use the `.mdc` extension."

Frontmatter fields, verbatim:

> "the three frontmatter fields interact to determine when a rule is included: | `alwaysApply` | `description` | `globs`"

**Brownfield mechanism 1 — generation command**, verbatim:

> "Type `/create-rule` in Agent and describe what you want. Agent generates the rule file with proper frontmatter and saves it to `.cursor/rules`."

Noted honestly: `/create-rule` generates from a *description*, not from a codebase scan. It is a generation affordance, weaker as brownfield evidence than Claude Code's `/init` or Copilot's PR flow.

**Brownfield mechanism 2 — reads a pre-existing standard file**, verbatim:

> "`AGENTS.md` is a simple markdown file for defining agent instructions. Place it in your project root as an alternative to `.cursor/rules`"

**Nested / monorepo adoption**, verbatim:

> "Nested `AGENTS.md` support in subdirectories is now available. You can place `AGENTS.md` files in any subdirectory of your project, and they will be automatically applied when working with files in that directory or its children."

**Verdict: FULL on both sub-axes** — generation command plus documented ingestion of a pre-existing root file.

---

### 4. GitHub Copilot — `.github/copilot-instructions.md`

**URL:** https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions | **last_verified:** 2026-08-16 | **method:** WebFetch, extraction-with-quotes against canonical URL

**Overlay location**, verbatim:

> "These are specified in a `copilot-instructions.md` file in the `.github` directory of the repository."

**Scoped instructions directory**, verbatim:

> "These are specified in one or more `NAME.instructions.md` files within or below the `.github/instructions` directory in the repository."

Frontmatter, verbatim:

> "At the start of the file, create a frontmatter block containing the `applyTo` keyword. Use glob syntax to specify what files or directories the instructions apply to."

**Cross-vendor interop — the widest in the roster**, verbatim:

> "You can create one or more `AGENTS.md` files, stored anywhere within the repository. When Copilot is working, the nearest `AGENTS.md` file in the directory tree will take precedence."

> "Alternatively, you can use a single `CLAUDE.md` or `GEMINI.md` file stored in the root of the repository."

**Brownfield mechanism — the agent installs its own overlay via pull request**, verbatim:

> "Copilot will start a new session, which will appear in the list below the prompt box. Copilot will create a draft pull request, write your custom instructions, push them to the branch, then add you as a reviewer when finished, triggering a notification."

This is the most *repo-native* brownfield adoption mechanism found: the overlay arrives as a reviewable PR against an existing codebase, subject to normal code review, rather than as a local file write.

**Verdict: FULL on both sub-axes.**

---

### 5. Windsurf (rebranded Devin Desktop) — PARTIAL

**Attempted primary URLs:** `https://docs.windsurf.com/windsurf/cascade/memories` (DNS **NXDOMAIN**); `https://windsurf.com/university/general-education/creating-modifying-rules` (**308 permanent redirect** to `https://devin.ai/resources/university`, which returned **HTTP 429 Too Many Requests**)
**last_verified:** 2026-08-16 | **method:** **(via WebSearch synthesis of canonical URL)** + independent primary cross-attestation

**What WebSearch synthesis reports** (tagged, not treated as primary):

- Workspace rules live in the `.windsurf/rules` directory of the repo; global rules are separate.
- Character limits: 12,000 total across global + workspace; global rules file caps at 6,000.
- Post-rebrand, `.devin/rules/` is preferred with `.windsurf/rules/` kept as a fallback, and the legacy single `.windsurfrules` file at workspace root is still read.

**Independent primary cross-attestation** — from lens 2's official Anthropic doc, verbatim:

> "`/init` also reads `AGENTS.md`, `.devin/rules/`, `.windsurf/rules/` or `.windsurfrules`, and `.clinerules`."

This confirms, from a primary source, that all three Windsurf/Devin paths exist and are real enough for a rival vendor to parse them. It does **not** confirm Windsurf's own generation tooling.

**Brownfield note.** The legacy-file fallback (still reading `.windsurfrules` after moving to `.windsurf/rules/`, and reading `.windsurf/rules/` after rebranding to `.devin/rules/`) is itself a brownfield-compatibility behavior — the vendor kept reading what existing repos already had. But this rests on WebSearch synthesis and is scored PARTIAL, not FULL.

**Verdict: PARTIAL — path and format corroborated; brownfield generation tooling unverified at primary. Not counted toward the 4.**

---

### 6. Cline — `.clinerules` — PARTIAL

**Attempted primary URLs:** `https://docs.cline.bot/features/cline-rules` (DNS timeout); `https://docs.cline.bot/customization/cline-rules` (same host, unreachable); `https://cline.bot/blog/clinerules-version-controlled-shareable-and-ai-editable-instructions` (**NXDOMAIN**)
**last_verified:** 2026-08-16 | **method:** **(via WebSearch synthesis of canonical URL)** + primary path/format from the Cline org's own repo + cross-attestation

**Primary fragment obtained** from `https://raw.githubusercontent.com/cline/clinerules/main/README.md` (Cline org repo — primary, but a community rule *collection*, so narrow):

> ".clinerules/ directory"

> "new Markdown file (`.md`)"

Reported honestly: that README documents contributing *to the collection*, not installing rules into a consumer repo. It confirms path and format; nothing more.

**What WebSearch synthesis reports** (tagged, not treated as primary):

- The `.clinerules/` folder lives in the project root; instructions split into multiple focused files (`01-coding-style.md`, etc.).
- Cline processes all `.md` and `.txt` files inside `.clinerules/`, combining them into a unified rule set; numeric prefixes are optional.
- Committed to git: instructions gain history, can be reverted, and are reviewable in pull requests.
- Team adoption: a new team member clones the repository and immediately has the same project-specific guidelines.
- Workspace rules take precedence over global rules on conflict.

**Independent primary cross-attestation:** the same Anthropic `/init` sentence quoted above names `.clinerules` as a real, parseable path.

**Brownfield note.** The clone-and-inherit story is a genuine brownfield adoption path, and the canonical blog title itself ("version-controlled, shareable, and AI-editable instructions") points at self-editing rules — which would be leg-(c)-relevant. **That could not be verified: the vendor domain did not resolve. It is recorded as an unverified lead, not as evidence, and is not counted anywhere in this document.**

**Verdict: PARTIAL — path and format corroborated from the org's own repo; adoption tooling unverified at primary. Not counted toward the 4.**

---

## Cross-cutting finding — the class converged on a shared pull-in target

This was not what the dispatch asked, and it is the most useful thing the study found.

Every lens either **is** `AGENTS.md`, **reads** `AGENTS.md`, or **is read by** a tool that reads `AGENTS.md`:

| Lens | Relationship to the shared target |
|---|---|
| AGENTS.md | Is the target. Root file, nearest-wins, Linux Foundation stewarded |
| Cursor | "Place it in your project root as an alternative to `.cursor/rules`" — accepts it directly |
| GitHub Copilot | "You can create one or more `AGENTS.md` files, stored anywhere within the repository" — plus accepts `CLAUDE.md` and `GEMINI.md` |
| Claude Code | Does **not** read it natively; imports it via `@AGENTS.md` or symlink; `/import` copies it in |
| Windsurf / Devin | Read by Claude Code `/init` under `CLAUDE_CODE_NEW_INIT=1`; Devin appears on the AGENTS.md supporter list |
| Cline | Read by Claude Code `/init` under the same flag |

**Consensus on convergence: 5 of 6 lenses interoperate with `AGENTS.md` directly; 1 (Claude Code) interoperates by documented import rather than native read.** No lens ignores it.

**The counter-evidence, stated plainly so the finding is not oversold.** Convergence is on the *interop target*, not on a single file. Every vendor still ships its own path, and Anthropic explicitly declines to read the standard natively. The realistic reading is: the class has a **lingua franca with adapters**, not a settled single location. Any pull-in kit that assumes one canonical filename will be wrong for at least one major tool.

---

## Synthesis

**The overlay shape is settled: 6 of 6, uncontradicted.** Every lens puts agent-consumable context in **plain markdown at a conventional, tool-discovered path inside the consumer repo**, committed to version control, discovered by directory-tree walk with nearest-file-wins or glob-scoped frontmatter. Six independently-built products — an open standard, three IDE/agent vendors, a platform vendor, and an extension — arrived at structurally the same answer. Nothing in the roster stores project instructions in a database, a cloud profile, or a tool-local config directory.

**Brownfield is not an afterthought in this class — it is the primary adoption mode: 4 of 6 at primary source.** This is the finding that moves leg (a). The four verified lenses each ship a *different* mechanism, and the mechanism diversity is itself evidence that brownfield adoption was designed for rather than tolerated:

| Mechanism | Lens | What it does |
|---|---|---|
| **Scan-and-generate** | Claude Code `/init` | Reads the existing codebase, writes the overlay from what it discovers |
| **Non-destructive on collision** | Claude Code `/init` | "If a CLAUDE.md already exists, `/init` suggests improvements rather than overwriting it" |
| **Cross-vendor import** | Claude Code `/import`, `/init` | Ingests five rival overlay formats instead of colliding with them |
| **PR-based install** | GitHub Copilot | The agent writes the overlay and opens a reviewable draft PR against the repo |
| **Migrate-and-symlink** | AGENTS.md | Rename what exists, symlink for backward compatibility |
| **Legacy-path fallback** | Windsurf/Devin *(partial)* | Keeps reading old paths after each rename so existing repos keep working |
| **Clone-and-inherit** | Cline *(partial)* | Repo-committed rules arrive with the checkout |

**The greenfield axis turned out to be uninformative.** All six pass structurally and none documents it as a scenario. A static markdown file at a fixed path cannot fail greenfield. The parent doc's leg (a) bundled greenfield and brownfield into one claim; this study finds the greenfield half is nearly vacuous for this class and **brownfield is where all the real evidence lives**. That is a refinement of the question, not just an answer to it.

**Why this class scored 2/6 in the parent and 4/6 here — the reason is the unit of analysis, not a contradiction.** The parent's roster was process/state frameworks (ICM, MetaGPT, CrewAI, BMAD, Manus, Anthropic). Four of those are *frameworks you import into your program* or *products you use*, structurally incapable of being dropped into someone else's repo. This roster is exclusively *repo-resident conventions*, where being dropped into a repo is the entire point. **The two studies do not disagree; they sampled different populations.** The parent doc's leg-(a) score of 2/6 remains the correct answer for *its* roster.

**The finding that limits the win — and it is the same limit the parent identified.** All six carry **instructions**, none carries **process/cycle state**. The brownfield generators produce build commands, test commands, and discovered conventions. Not one produces or maintains a cycle-status file, a phase record, or a handover. So `scan-the-codebase-then-generate-instructions` is now well-precedented at N=4; `scan-the-codebase-then-generate-process-state` remains precedented only by BMAD's `*document-project` from the parent study. The mechanism transfers; the payload does not.

**Outlier worth naming.** Claude Code is the only lens that both refuses the shared standard natively *and* ships the most complete brownfield tooling. Structurally consistent: it is the runtime vendor, so it can afford its own format because it also controls the importer that reconciles everyone else's. Same structural explanation the parent doc gave for why Anthropic was the only lens to satisfy leg (c).

---

## Recommendation

**Adopt the agent-config overlay convention as the pull-in shape for the ICM consumer kit, and copy the brownfield mechanism from Claude Code and GitHub Copilot rather than inventing one.**

The evidence supports this at N=4 primary-verified, uncontradicted at N=6. Concretely, three design commitments fall out of the comparison and each is citation-backed:

1. **Ship an installer that scans before it writes, and degrades to advisory on collision.** Claude Code's "`/init` suggests improvements rather than overwriting it" and Copilot's draft-PR flow are the two verified patterns. The kit should never clobber an existing file in a consumer repo; that behavior is what makes an overlay adoptable into a repo someone already depends on. This is the single most transferable line in the study.
2. **Ingest rival conventions instead of colliding with them.** Claude Code reads five other vendors' paths; Cursor and Copilot both accept `AGENTS.md`; Copilot additionally accepts `CLAUDE.md` and `GEMINI.md`. A kit that demands a clean slate is the outlier in this roster. At minimum the ICM kit should read an existing `AGENTS.md`/`CLAUDE.md` at install time and fold it in.
3. **Do not expect the overlay to enforce anything.** Re-confirmed verbatim on this fetch: "CLAUDE.md instructions shape Claude's behavior but are not a hard enforcement layer." Files shape behavior; hooks enforce. The kit needs both, and production-framework already has the hook surface.

**What this recommendation does not license.** It does not license claiming enterprise precedent for a *process-state* overlay. The four verified lenses justify the **pull-in shape and the install mechanism** — nothing about carrying cycle state in the overlay, which is leg (b)'s separate (and stronger, 6/6) evidence base. Combining them is a design synthesis by production-framework, not an observed industry pattern, and should be labeled as such in the ADR.

---

## Implications — how the parent doc's verdict changes

**Unchanged, explicitly:**

- **Leg (b) — process/cycle state as plain files: 6 of 6, BINDING.** Not re-tested. Stands.
- **Leg (c) — observed failures loop back into the scaffold: 1 of 6, NOT SUPPORTED.** Not re-tested. Stands as a documented deviation. *(One unverified lead surfaced: Cline's canonical blog is titled "version-controlled, shareable, and AI-editable instructions," which hints at self-editing rules. The domain did not resolve. It is not counted, and it is not evidence — but it is a cheap, high-value target for any future leg-(c) dispatch.)*

**Changed:**

| Claim | Parent verdict | Re-scoped verdict |
|---|---|---|
| Leg (a) — pull-in overlay, greenfield **and** brownfield | **2 of 6 — WEAK**, below floor | **4 of 6 primary, 6 of 6 uncontradicted — CLEARS N>=3** |
| Justification status for building leg (a) | "documented deviation" on a two-exemplar mechanism match | **Citation-clean.** No deviation memo required for the overlay shape or its install mechanism |
| Which mechanism to copy | BMAD `*document-project` + Anthropic `/init` | Same two, now joined by Copilot's PR-install and AGENTS.md's migrate-and-symlink. **Non-destructive-on-collision** is the specific behavior to copy |

**Unchanged, and this is the important part:** the parent doc's **conjunction** verdict — (a AND b AND c) supported by only 1 of 6 — **does not move**. None of the six lenses here satisfies (b) or (c). Leg (a) clearing its floor as an isolated claim does not make the conjunction supported; it removes one of the two deviations the CTO would otherwise have had to sign off. The program still carries exactly one under-precedented leg: **(c)**.

**Net effect on the adoption program:** two deviations become one. Build the overlay shape on citations; keep the deviation memo for failure-write-back only.

---

## Citations

Every claim above maps to one of these. Verbatim quotes only; no paraphrase is cited as a quote.

| # | Quote (verbatim) | Source | URL | last_verified | verification_method |
|---|---|---|---|---|---|
| C1 | "A simple, open format for guiding coding agents" | AGENTS.md official site | https://agents.md/ | 2026-08-16 | WebFetch (round-3 retry) |
| C2 | "Create an AGENTS.md file at the root of the repository." | AGENTS.md official site | https://agents.md/ | 2026-08-16 | WebFetch |
| C3 | "Rename existing files to AGENTS.md and create symbolic links for backward compatibility." | AGENTS.md official site | https://agents.md/ | 2026-08-16 | WebFetch |
| C4 | "used by over 60k open-source projects" | AGENTS.md official site | https://agents.md/ | 2026-08-16 | WebFetch |
| C5 | "Place another AGENTS.md inside each package. Agents automatically read the nearest file in the directory tree, so the closest one takes precedence." | AGENTS.md official site | https://agents.md/ | 2026-08-16 | WebFetch |
| C6 | "AGENTS.md is now stewarded by the Agentic AI Foundation under the Linux Foundation." | AGENTS.md official site | https://agents.md/ | 2026-08-16 | WebFetch |
| C7 | "Run `/init` to generate a starting CLAUDE.md automatically. Claude analyzes your codebase and creates a file with build commands, test instructions, and project conventions it discovers. If a CLAUDE.md already exists, `/init` suggests improvements rather than overwriting it." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C8 | "Running [`/init`] reads Cursor rules, in `.cursor/rules/` or `.cursorrules`, and Copilot rules, in `.github/copilot-instructions.md`, and incorporates the relevant parts into the generated `CLAUDE.md`. With `CLAUDE_CODE_NEW_INIT=1` set, `/init` also reads `AGENTS.md`, `.devin/rules/`, `.windsurf/rules/` or `.windsurfrules`, and `.clinerules`." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C9 | "You can also run [`/import`] to bring a supported coding agent's configuration into Claude Code, which appends a one-time copy of instruction files such as `AGENTS.md` to the matching `CLAUDE.md` and carries over MCP servers, commands, subagents, and skills." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C10 | "These instructions are shared with your team through version control, so focus on project-level standards rather than personal preferences." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C11 | "Claude Code reads `CLAUDE.md`, not `AGENTS.md`. If your repository already uses `AGENTS.md` for other coding agents, create a `CLAUDE.md` that imports it so both tools read the same instructions without duplicating them." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C12 | "CLAUDE.md instructions shape Claude's behavior but are not a hard enforcement layer." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C13 | "For larger projects, you can organize instructions into multiple files using the `.claude/rules/` directory. This keeps instructions modular and easier for teams to maintain." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C14 | "Set `CLAUDE_CODE_NEW_INIT=1` to enable an interactive multi-phase flow. `/init` asks which artifacts to set up: CLAUDE.md files, skills, and hooks. It then explores your codebase with a subagent, fills in gaps via follow-up questions, and presents a reviewable proposal before writing any files." | Anthropic Claude Code docs | https://code.claude.com/docs/en/memory | 2026-08-16 | WebFetch, full-page markdown |
| C15 | "Project rules live in `.cursor/rules` as `.mdc` files and are version-controlled." | Cursor official docs | https://cursor.com/docs/context/rules | 2026-08-16 | WebFetch, extraction-with-quotes |
| C16 | "Type `/create-rule` in Agent and describe what you want. Agent generates the rule file with proper frontmatter and saves it to `.cursor/rules`." | Cursor official docs | https://cursor.com/docs/context/rules | 2026-08-16 | WebFetch, extraction-with-quotes |
| C17 | "`AGENTS.md` is a simple markdown file for defining agent instructions. Place it in your project root as an alternative to `.cursor/rules`" | Cursor official docs | https://cursor.com/docs/context/rules | 2026-08-16 | WebFetch, extraction-with-quotes |
| C18 | "Nested `AGENTS.md` support in subdirectories is now available. You can place `AGENTS.md` files in any subdirectory of your project, and they will be automatically applied when working with files in that directory or its children." | Cursor official docs | https://cursor.com/docs/context/rules | 2026-08-16 | WebFetch, extraction-with-quotes |
| C19 | "These are specified in a `copilot-instructions.md` file in the `.github` directory of the repository." | GitHub Copilot official docs | https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions | 2026-08-16 | WebFetch, extraction-with-quotes |
| C20 | "These are specified in one or more `NAME.instructions.md` files within or below the `.github/instructions` directory in the repository." | GitHub Copilot official docs | (same as C19) | 2026-08-16 | WebFetch, extraction-with-quotes |
| C21 | "At the start of the file, create a frontmatter block containing the `applyTo` keyword. Use glob syntax to specify what files or directories the instructions apply to." | GitHub Copilot official docs | (same as C19) | 2026-08-16 | WebFetch, extraction-with-quotes |
| C22 | "You can create one or more `AGENTS.md` files, stored anywhere within the repository. When Copilot is working, the nearest `AGENTS.md` file in the directory tree will take precedence." | GitHub Copilot official docs | (same as C19) | 2026-08-16 | WebFetch, extraction-with-quotes |
| C23 | "Copilot will start a new session, which will appear in the list below the prompt box. Copilot will create a draft pull request, write your custom instructions, push them to the branch, then add you as a reviewer when finished, triggering a notification." | GitHub Copilot official docs | (same as C19) | 2026-08-16 | WebFetch, extraction-with-quotes |
| C24 | ".clinerules/ directory" / "new Markdown file (`.md`)" | Cline org repo (community rule collection) | https://raw.githubusercontent.com/cline/clinerules/main/README.md | 2026-08-16 | WebFetch raw markdown — **narrow: documents contributing to the collection, not consumer install** |
| C25 | Windsurf workspace rules in `.windsurf/rules`; 12,000-char total / 6,000-char global limits; `.devin/rules/` preferred post-rebrand with `.windsurf/rules/` and `.windsurfrules` as fallbacks | Windsurf/Devin | https://docs.windsurf.com/windsurf/cascade/memories (unreachable) | 2026-08-16 | **(via WebSearch synthesis of canonical URL)** — path independently corroborated by C8 |
| C26 | Cline `.clinerules/` folder at project root; all `.md`/`.txt` combined; committed to git and reviewable in PRs; new team members clone and inherit; workspace overrides global | Cline | https://docs.cline.bot/customization/cline-rules (unreachable) | 2026-08-16 | **(via WebSearch synthesis of canonical URL)** — path independently corroborated by C8 |
| C27 | "IDE rule-file conventions with no process/state layer... Meet (a) but carry *instructions* only, not process/cycle state." | Parent research doc, line 49 | `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md` | 2026-08-16 | Local Grep |
| C28 | "the CTO should either accept it as a documented deviation... or authorize a narrow follow-up dispatch re-scoped to pull-in agent-config overlays... which would very likely clear N>=3 on the overlay shape alone." | Parent research doc, line 365 | `docs/research/icm-pull-in-context-scaffolds-2026-08-16.md` | 2026-08-16 | Local Grep |

---

## Methodology disclosure

**Tool budget:** 15 of 15 calls used. Stopped at the ceiling per the direct-comparison budget rule rather than continuing to search.

**Access failures — every one disclosed, none silently worked around:**

| Failure | Effect | Fallback taken |
|---|---|---|
| `agents.md` — DNS `ETIMEOUT` on round 1 | Delayed lens 1 | Retried in round 3, **succeeded**; raw GitHub README used in between and found too thin to cite alone |
| `docs.cline.bot` — DNS `ETIMEOUT`; `cline.bot` — DNS `ENOTFOUND` | Lens 6 could not be verified at primary | WebSearch synthesis (tagged) + Cline org repo raw README + cross-attestation from C8. **Scored PARTIAL, excluded from the count** |
| `docs.windsurf.com` — DNS `ENOTFOUND` | Lens 5 could not be verified at primary | WebSearch synthesis (tagged) + cross-attestation from C8. **Scored PARTIAL, excluded from the count** |
| `windsurf.com/university/...` — **308 cross-host redirect** to `devin.ai` (June 2026 rebrand), redirect target then returned **HTTP 429** | Second Windsurf attempt failed | No further retry — call ceiling reached |
| **`gh` CLI not installed** (`bash: gh: command not found`) | Preferred tool per ACI precedence was unavailable for both GitHub-repo lookups | Fell back to `raw.githubusercontent.com` via WebFetch. Worth fixing: `gh` is the correct channel for repo-bound questions and its absence cost this dispatch a round |

**Quote-fidelity tiering — stated because it affects how much weight each citation carries:**

- **Tier 1 (highest):** Claude Code (C7-C14). Full page markdown was returned; quotes are verbatim from the raw document and were read directly.
- **Tier 2:** AGENTS.md, Cursor, GitHub Copilot (C1-C6, C15-C23). WebFetch returned marked-verbatim extractions against the canonical URL. Presented as verbatim on the extractor's marking; **not** re-verified against raw HTML. A re-fetch is the correct check if any single quote becomes load-bearing for a shipping decision.
- **Tier 3 (tagged, not counted):** Windsurf, Cline (C25, C26). WebSearch synthesis of canonical URLs. Reported as claims, never as quotes. **The verdict does not depend on them** — removing both leaves 4 primary lenses, still above the floor.

**Sources deliberately discarded.** Search returned DeepWiki wiki pages, `awesome-windsurfrules` community lists, Medium posts, and several SEO knowledge-base pages for both weak lenses. Per the source-quality heuristic these were used for canonical-URL discovery only and are cited nowhere in this document, including for the Tier 3 claims, which were drawn from search-result synthesis of vendor-canonical pages rather than from those aggregators.

**Anti-fabrication statement.** No citation in this document was supplied from training data. Every path, command name, and limit above traces to a fetched source or is explicitly tagged Tier 3. Where a promising lead could not be verified — Cline's "AI-editable instructions," which would have been leg-(c) relevant — it is recorded as an unverified lead and counted nowhere.

**Self-rubric (all five must pass):**

| # | Criterion | Result |
|---|---|---|
| 1 | Factual accuracy | **PASS** — every synthesis claim maps to C1-C28; Tier 3 claims are marked in-line wherever used |
| 2 | Citation accuracy | **PASS** — 26 of 28 from primary URLs; the 2 exceptions carry the `(via WebSearch synthesis of canonical URL)` tag and canonical URLs |
| 3 | Completeness | **PASS** — every axis has a value for all 6 lenses; `n/a` rows state the reason |
| 4 | Source quality | **PASS** — 4 lenses on official vendor docs / the standard's own site; 2 explicitly downgraded and excluded from the count; zero aggregator citations |
| 5 | Tool efficiency | **PASS** — 15/15, stopped at ceiling with the floor already cleared |
