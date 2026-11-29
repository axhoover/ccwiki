# Formalizations (prove2.me)

**Built on `claude/project-thread-eocdg1`.** How the reader shows the Lean
formalizations cryptology.city links to on [prove2.me](https://prove2.me)
since wiki PR #69 (2026-11-29), and a design, not built, for proposing an
unproven result to prove2.me from the app.

## 1. What the wiki records

- A page's frontmatter `formal` lists prove2.me items, the one its Statement
  is about first: `theorem:` or `definition:` (a Lean name), `prove2me:` (a
  lower-case UUID), `covers: statement | part` on a reduction page's first
  entry, `variant:` on an object page (the wiki's `schema/README.md`
  § Formalizations; `scripts/formal.mjs`).
- `relations.json` carries the entries, ids only, as `formal` on the
  reduction, object or variant record (`docs/relations-json.md` § `formal`).
- `.formal/status.json` holds each item's prove2.me status (Open, Proved,
  Disproved; definitions have none), refreshed weekly by the orchestrator with
  a prove2.me API key. Nothing is fetched at build time.

At wiki `d4a2874`: 13 reduction pages and 7 objects or variants list items;
all 24 theorems in the snapshot are Proved, and 3 definitions.

## 2. What CCwiki reads

The **manifest**, not the frontmatter. `Frontmatter` does not parse lists of
mappings, on purpose, and the manifest already splits a page's entries
between the page and its variants. `FormalItem` (in
`Sources/CCwiki/Wiki/Formalization.swift`) is one entry; `RelationObject.formal`
and `Relation.formal` hold them in page order. An entry with an unknown kind,
no Lean name, or an id that is not a lower-case UUID is dropped, as the
site's `formalEntries` drops it; the id goes into a URL.

The **snapshot**, from the clone, like the manifest: `FormalStatusSnapshot`.
It is read in the same `ContentScan` as the manifest, so the two describe one
commit, and fingerprinted (`ContentFingerprints.formalStatus`); a change sets
`LibraryChanges.formalStatusChanged`, which re-renders every page reader, as a
manifest change does. A status counts only when the record's kind and Lean
name match the entry (`status(of:)`), and a reduction shows the joint status
of all its theorems (`jointStatus(of:)`): "proved" only when every one is.

## 3. What the reader shows

A port of the wiki's `quartz/plugins/transformers/formalLinks.ts`
(`FormalLinks`), with its tests ported in `FormalizationTests`.

- **Reduction pages:** the first entry is a part of the relation-meta line,
  after the sources and before the security loss:
  `Fully black-box reduction · SCH91 · Lean: proved ↗ · security loss: …`.
  The link's tooltip is the Lean name and "+N milestones". `covers: part`
  reads "Lean: part, proved". The part is built by `FormalLinks.metaPart` and
  passed to `RelationMeta.line(formal:)`, so it is in the same single splice
  `SourceLineMap` already accounts for. `ccwiki.js` gives the line's web link
  the `external` arrow, as the site's CrawlLinks does.
- **Object pages:** a `relation-meta` line under the H1 for the page's own
  items, and one under each variant's heading: "Formal definition:
  CryptologyCity_SchnorrROM ↗" for a definition, "Lean: proved ↗" for a
  theorem. These are sent as `RenderRequest.formal` and inserted after render
  (`insertFormalLines` in `ccwiki.js`), not spliced into the Markdown: a
  variant's line sits mid-page, and `SourceLineMap` knows of exactly one
  inserted run. Built from text nodes, never parsed. The inserted lines carry
  no `data-source-lines`, so a selection in one maps to no source line.
- Links open in the browser (`openExternal`), like every web link.
- Link previews leave the formalization out (`RelationMeta.parts` defaults
  `formal` to nil), as before.

Differences from the site, all deliberate: the separator is the reader's
no-break-space dot; two variants that share a heading share one line in
manifest order rather than frontmatter order (no page does this).

Checked in a browser (Playwright, the real `Resources/web`) against the
identification-scheme and DLOG ⇒ Schnorr pages. Not checked in the app: no
Mac in the session that wrote it, so `make shots` was not run.

## 4. "Formalize on prove2.me" for an unformalized result (§4.4 built, the rest not)

The ask: from a result the wiki states but no one has formalized, start an
agent that sets up a prove2.me mission for it.

### 4.1 What prove2.me provides (read 2026-11-29, as documentation)

Sources: `https://prove2.me/start.md`,
`https://prove2.me/references/mission_captain.md`, and the public workspace
`github.com/prove2me/prove2me_workspace`. The cloud session that wrote this
could not reach prove2.me; they were read in the maintainer's browser pane.

- **The harness already exists.** `prove2me_workspace` is the agent skill
  (`SKILL.md` plus `references/*.md`) and the working tree agents use:
  `Definitions/`, `Theorems/` (each ending `by sorry`), `Solutions/`, the
  pinned Lean and Mathlib toolchain (elan), and scripts for uploading a whole
  Lean project. CCwiki should drive an agent with that skill, not restate
  it, just as `PromptComposer` defers to the wiki's own contract.
- **A mission** is a goal theorem, the definitions it needs, and milestone
  theorems, with a type (`ResearchPaper`, `Textbook`, `OpenProblem`) and
  field tags. A **mission proposal** is its private staging area:
  `POST /api/v1/mission-proposals` (name, description, `mission_type`,
  `field_ids`, optional `visibility: "private"`), then draft items through
  `POST /mission-proposals/:id/items` (`kind: theorem | definition |
  reference`, plus the `/submit-problem` / `/submit-definition` body:
  `theorem_name`, `formal_statement` ending in `:= by sorry`,
  `natural_language_statement`, `preamble`, `source`, `tags`). A milestone
  list goes in through `/mission-proposals/:id/milestones`. Drafts are not
  compiled at upload and stay editable.
- **The human gate is built in.** Only the human can confirm each item and
  click **Submit Proposal** on the website, which compiles and publishes
  every draft (immutably) and sends the mission to a moderator. A private
  proposal goes live as a private mission without review.
- **Read-backs**: each draft item should carry a blind natural-language
  account of what its Lean code asserts, written by a separate auditor agent
  given only the code and `references/mission_auditor.md`.
- Search before drafting: `GET /theorems?q=` and `GET /definitions?q=`,
  and add an existing item as a `reference` rather than a duplicate.

The wiki's existing items are this pattern already: published by the
maintainer under the `CryptologyCity` namespace
(`Definitions/Def_CryptologyCity_DLogIdentification` and the like), tagged
`cryptology-city`, each with `source` linking the wiki page.

### 4.2 Where the command appears

On a reduction page with no `formal`, or whose formalization reads "part"
or "open"; later, an object page without a formal definition. The page menu
and the inspector get **Formalize on prove2.me…**, which opens a sheet
showing the Statement, the hypotheses' and conclusion's pages, any existing
`formal` items and `rationale.formal`, and the reference it cites.

### 4.3 The job

A new job kind next to ingestion and correction (`Jobs/`), with the same
non-negotiables (PLAN.md §3):

1. **Workspace.** A clone of `prove2me_workspace` kept under Application
   Support, pulled before each job, and a git worktree of it per job, as
   `GitService.addWorktree` does for the wiki. The Lean toolchain is the
   workspace's (`SKILL.md`). Preflight checks for `lake` the way it checks
   for `claude` and `git` today.
2. **Agent.** `claude` in the worktree with a new `prompts/formalize.md`:
   the wiki page, the pages it links, the cited reference page, and an
   instruction to follow the workspace's `SKILL.md` and
   `references/mission_captain.md` for everything about prove2.me. Search
   first, reuse `CryptologyCity` definitions as `reference` items, write the
   goal and milestones into `Definitions/` and `Theorems/`, and compile
   locally. A second, blind agent writes each read-back.
3. **Sealed.** The agent gets no prove2.me key, as it gets no `gh` or push
   credentials today. It can read prove2.me's public pages, but anything it
   would create is a file in the worktree, plus a `proposal.json` (name,
   description, type, fields, items, order, milestones) for CCwiki to send.
4. **Review.** The job stops in `awaitingReview`. The review shows each Lean
   item beside its read-back and the wiki's Statement, and the proposal's
   text. Nothing has left the Mac.
5. **Approve** sends the proposal: CCwiki itself, with the maintainer's
   prove2.me key from Keychain, creates a private-by-default **Draft**
   proposal and uploads its items and milestones. That is as far as CCwiki
   goes. It never submits a proposal or calls `make-public`: the maintainer
   confirms each item and submits on prove2.me, as the platform requires.
6. **Back to the wiki.** Once the items are published and have ids, a
   follow-up job (or the next correction job) drafts the wiki PR that adds
   the page's `formal` entries and `rationale.formal`. It is a draft PR, as
   always.

### 4.4 A first step that needs no API (built)

**As built:** Wiki → **Copy Formalization Brief**, enabled on a reduction
page whose Statement is not yet formalized in full and proved
(`FormalizationBrief.isOpen`). It copies Markdown (`FormalizationBrief.text`):
the statement, its hypotheses and conclusion with their site URLs, kind,
class, model, sources and loss, what is formalized already with statuses and
`rationale.formal`, the page body, and the wiki's conventions
(`CryptologyCity` namespace, `cryptology-city` tag, the `formal` follow-up),
pointing at prove2.me's own skill for everything else. It sends nothing.
Not yet on object pages. The design as first proposed:

Before any of 4.3, the sheet can offer **Copy Formalization Brief**: the
Statement, the linked definitions, the reference, the wiki's `formal`
conventions and a pointer to `prove2.me/start.md`, as text for whatever
agent the maintainer already runs in a `prove2me_workspace`. Cheap, and it
tests whether the brief is the right one.

### 4.5 Open questions for the maintainer

- Private or public proposals by default (private skips moderator review,
  but nobody else can contribute).
- `ResearchPaper` per cited paper (prove2.me's rule: one paper, one
  mission), or one standing Cryptology City mission that collects milestones.
- Whose key: the maintainer's alone, or each reader's own account.
