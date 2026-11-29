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

## 4. Not built: "prove this" for an open result

The ask: from a result the wiki states but no one has formalized, start an
agent that opens a prove2.me "mission" for it.

What is known, from the wiki repo only (prove2.me itself was unreachable
from the session that wrote this, so nothing below about its API beyond these
calls is verified):

- The API base is `https://prove2.me/api/v1`. `POST /agent/refresh` with
  `{ "api_key": … }` returns an `access_token`; `GET /theorems/:id` and
  `GET /definitions/:id` return records with `theorem_name` / `status` and
  `definition_name` / `definition` (`scripts/sync-formal-status.mjs`).
- How a mission or theorem is created on prove2.me is not documented in
  either repo.

Two candidate targets in the reader:

1. A reduction page that lists **no** `formal`: the open result is the
   page's Statement.
2. A page whose `formal` reads "part" or "open": the rest of the Statement,
   or the Open milestones.

Proposed shape, consistent with CCwiki's non-negotiables (PLAN.md §3):

- A **Formalize on prove2.me…** command (page menu and inspector) on those
  pages, opening a sheet that shows the Statement, the hypotheses' and
  conclusion's pages, any existing `formal` items and `rationale.formal`.
- It runs a **job** like a correction job (`CorrectionJobRunner`): `claude`
  in a throwaway worktree with a new `prompts/formalize.md`, which reads the
  wiki's own contract (`schema/README.md` § Formalizations) rather than
  restating it. The agent drafts the Lean statement and whatever prove2.me
  needs to open the mission.
- **Nothing leaves the Mac without approval.** The job stops in
  `awaitingReview` with the draft. Approval does two separate things the
  maintainer sees first: creates the prove2.me item (with the user's own
  prove2.me key from Keychain, never in the agent's environment, as `gh`
  credentials are kept from agents today), and, once there is an id, opens a
  draft wiki PR adding the `formal` entry. CCwiki never merges it.
- Until prove2.me's creation API is known, a cheaper first step: the sheet
  composes the Lean statement and the context as text and copies it, or
  opens prove2.me in the browser, with no API call at all.

Open questions for the maintainer: what a prove2.me mission is and its
creation endpoint; whose key creates it; whether a draft Lean statement
should be reviewed in the wiki first.
