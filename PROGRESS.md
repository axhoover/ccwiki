# Progress

Running log. Append an entry per meaningful change: what you did, what you
learned, what surprised you (`SWIFTUI-RULES.md` §10.1). Newest at the top.

---

## 2026-11-29 — prove2.me formalizations, after wiki PR #69

The wiki now links Lean formalizations on prove2.me: `formal` on
reductions, objects and variants in `relations.json`, and a weekly status
snapshot at `.formal/status.json`. The reader shows them as the site does
([plans/formalizations.md](plans/formalizations.md)).

- `FormalItem`, `FormalStatusSnapshot` and `FormalLinks`
  (`Wiki/Formalization.swift`), a port of `formalLinks.ts`; the manifest
  decodes `formal`; the snapshot is read and fingerprinted with the
  manifest, and a change to it re-renders page readers.
- Reduction pages: "Lean: proved ↗" in the relation-meta line, after the
  sources. Object pages: lines under the H1 and variant headings, inserted
  by `ccwiki.js` after render so `SourceLineMap` is untouched.
- `FormalizationTests` ports the site's cases.
- The editor preview shows them too (a review finding: it had dropped
  the status and the object-page lines).
- Wiki → **Copy Formalization Brief** on a reduction not yet formalized
  in full: the result, what is formalized, the page and the wiki's
  conventions as Markdown, for an agent in a `prove2me_workspace`
  (plans/formalizations.md §4.4; Alex chose this first step over the full
  agent job of §4.3).

**Wiki drift found, not fixed here.** Since the golden file's wiki commit
(`ab81f02`, 2026-10-04) the manifest grew from 262 objects, 283 reductions
and 32 barriers to 681, 910 and 104. Against wiki `d4a2874`,
`derivations_reference.py --check-quotes` finds 42 of the curation's 117
quotes; 5 curated edges are gone and 18 changed. The app degrades as
designed (an unfound quote is never shown as the page's text), but the
curation and the golden file need a review round of their own, and
`--selftest` on the new manifest ran past 10 minutes and 4.6 GB before it
was stopped.

**Corpus CI against the wiki's HEAD** (`aea8233`, wiki PR #70). Fixed
here: the relation-meta corpus test now expects the formalization part,
and `RelationText` reduces TeX spacing (`\,`, `\;`, `\:`, `\>`, `\ `,
`\!`, `\quad`) that a barrier's `rationale.formal` brought. Wiki-side:
`\cal M` in the DKO13 abstract fails the macro check, so it goes to a
wiki PR of its own. LWE's link previews reached 81,125 bytes, so their budget is now 100 KB
(Alex's call).

The swiftui-pro, typography-designer and macos-design skills were not
installed in this session. No type style was added: the lines reuse
`.relation-meta`.

**Checks.** No Swift toolchain here; CI's `make check` on macOS is the
compile and test gate. `ccwiki.js` parses, and the lines were checked in
Chromium with the real `Resources/web` on two wiki pages.

---

## 2026-10-27 — Undo Close Tab and the count, after review

Six review findings on `claude/undo-close-tab-find-count`, each checked
against the code. All six were real; two fixes differ from what the
review proposed. One commit each, but the two stale-count findings share
one.

- **Undo Close Tab goes back where the tab was** (major). It put the tab
  in whichever reader was key: a closed window came back as a tab of
  another, a tab closed in window 1 opened in window 2, and with a paper
  or Jobs key it opened as a window though its own was open. Now a
  `ClosedTab` keeps its window number and the numbers of the tabs either
  side, nearest first, read from `tabbedWindows` during `willClose`.
  `ClosedTab.place(open:)` joins directly after the nearest open tab to
  its left, else directly before the nearest to its right
  (`ReaderWindowRequest.joinsAfter`, `WindowTabbing.join(ordered:)`),
  else opens a window of its own. A tab that came back counts as the
  window that reopened it (`AppModel.reopenedWindows`). The review
  proposed one neighbour each side. That fails if AppKit still lists the
  closed tabs as the next one closes: the middle tab names only closed
  neighbours and becomes a second window. Taking the nearest open one
  rebuilds a closed window in its order, whatever order its tabs closed
  in. Safari's one-⌘Z Undo Close Window is not built: one ⌘Z per tab.
- **The count clears whenever the page is drawn again.** A pull or a
  preference re-renders the page in place, keeping the location, and the
  bar kept "3 of 17" over replaced text. `WebController.renderGeneration`
  counts the page's "rendered" messages. The bar clears on it, in place of
  the location, and a find drops a count if it moved while the page
  answered. The page posts "rendered" before it answers any later script,
  so a count of the new page is caught.
- **Final sigma, and ß, æ, œ, ø, ł, đ, ð and ħ.** Find's ICU search
  collator equates letters NFKD leaves whole, and the count's total fell
  short ("strasse" found "Straße" in find, not in the count). Node 22's
  `Intl.Collator` (ICU 77) says which. Final sigma is sigma whatever the
  needle. The others equal their plain forms at primary strength only, as
  "é" does "e", not at tertiary as the review had ß, æ and œ, so they fold
  as accents do: the plain letters find them, and a needle with one finds
  only it.
- **VoiceOver announces the count**, as Safari's find bar speaks its
  result: `NSAccessibility.post` with `.announcementRequested`, high
  priority, on the reader's window.
- **The count keeps its width**: `.fixedSize(horizontal: true, vertical:
  false)`, as `SWIFTUI-RULES` §2.2 asks of a numeric counter. At a narrow
  reader it had truncated to "12 of 1…" while the field had room.

The swiftui-pro, typography-designer and macos-design skills were not
installed in this session. The work follows `SWIFTUI-RULES.md`: §2.2 for
the count's width, §3.2 in rebuilding the place from the closed tab's
record at each reopen rather than patching the stack, and `Theme.Fonts`
as it was; no type style was added.

**Checks.** No Swift toolchain here, so none of this has been compiled.
- `FindCountTests`' fixtures, extracted from the Swift as written, pass
  in node 22 against `ccwiki.js` over the same stand-in DOM. The new
  sigma and ß fixtures fail against the script before this change.
- A Python model of `ClosedTab.place` and the reopen loop, over every
  whole and partial close of two to four tabs and both ways AppKit may
  list closed tabs, rebuilt every window in order. `ClosedTabsTests`
  checks the same for three tabs, partial closes of four, and the
  neighbour rules.

**To check on a Mac:**
- [A, B, C], ⌘W on B, click another window, ⌘Z: B comes back between A
  and C in its own window. ⌘W on A, then ⌘Z: A comes back first.
- Two windows, close one, ⌘Z: it comes back as a window. A window of
  three tabs closed with the close button: three ⌘Z rebuild it in order.
  If it comes back as three windows, `tabbedWindows` no longer lists the
  closing tab during `willClose`.
- With a paper or the Jobs window key, ⌘Z: the tab goes back to its own
  reader window.
- The find bar: "3 of 17", then a pull that changes the page, or
  Settings' maintenance notices or link previews turned on or off, and
  the count goes. With VoiceOver on,
  each Return or ⌘G is spoken. At a narrow reader the field shrinks
  before the count does.

## 2026-10-27 — Undo Close Tab, and Find on Page's count

The two reader comforts [efficiency.md](plans/efficiency.md) §3.4 named as
first candidates, on `claude/undo-close-tab-find-count` from `main` at
`3fa8959` (v0.1.4). One commit each, then the docs, and three small
commits a re-read found: Undo Close Tab's menu item in `Commands` of its
own, escapes for the invisible characters in the count's tables, and the
count cleared when another page shows.

- **Edit ▸ Undo Close Tab (⌘Z).** A closed reader tab or window comes back
  as a tab of the key reader window, in front, or a window of its own with
  none, as ⌘T opens one. It has its page, Back and Forward, inspector and
  folders, at the heading it was read at. Ten are kept, most recent first,
  in memory only.
- **"3 of 17" in the find bar.** After each find, the page counts the
  matches and places the selected one. The bar says "3 of 17", "17
  matches" when it cannot tell which, or "No matches", in
  `Theme.Fonts.meta` with monospaced digits. Typing, or another page,
  clears it until the next find.

**Undo Close Tab, as built** ([reader-comforts.md](plans/reader-comforts.md)
§7 has the whole note):
- `sessionDidClose` keeps a `ClosedTab`: the session's `restorationState`
  and its reading anchor, what macOS keeps to restore a window. The pure
  `ClosedTabs` holds ten. A tab that showed nothing is not kept.
- `AppModel.reopenClosedTab(beside:)` takes the last one and returns a
  fresh `ReaderWindow` with its tabbing request. The window takes the tab
  with `takeReopenedTab(for:)` in place of its scene storage, so
  `SessionStartPlan` starts it as a restored window.
- **Why an item of its own, not Undo.** AppKit's Undo goes down the
  responder chain to the first responder's undo manager, which is how
  every field and the editor undo typing. SwiftUI cannot validate a
  replacement against the responder chain. Registering on a window's undo
  manager, as Safari does, does not fit native tabs: each tab is its own
  `NSWindow` with its own undo manager. So the item is
  `CommandGroup(after: .undoRedo)`, also ⌘Z, in `UndoCloseTabCommands`
  beside `CCwikiCommands`, whose body already holds ten groups, the most
  a `CommandsBuilder` block is sure to take. AppKit gives a key
  equivalent to the first enabled item that has it, so Undo keeps ⌘Z
  while text has typing to undo. The item is disabled while editable text
  (`NSText`, `isEditable`) is the key window's first responder, read on
  `NSApplication.didUpdateNotification`, since nothing is posted when the
  first responder changes. It reads it again when it runs, and beeps if
  text has the keyboard, as an empty Undo does (`SWIFTUI-RULES` §3.5).

**The count, as built** ([render-pipeline.md](plans/render-pipeline.md),
"Find on Page's count"): `CCwiki.findCount(needle)` reads the text
WebKit's find reads. That is the rendered text, without `display: none`
or `visibility: hidden`, with blocks, rows, cells and `<br>` ending runs,
and spaces collapsed but where `white-space` keeps them. It folds case,
compatibility forms, accents unless the needle has one, curly quotes,
soft hyphens and zero-width characters, as find does. Matches do not
overlap. `WKWebView.find` selects its match, and the count places it by
where the selection starts and ends.
- **KaTeX's MathML.** katex.min.css hides `.katex-mathml` with
  `clip-path: inset(50%)` in a 1px box out of the flow: rendered, so
  find matches its letters. Its TeX annotation is not rendered
  (`<semantics>` shows its first child only). The count reads the one
  and not the other. Only pseudocode has MathML; the page's own math is
  `output: "html"`.
- **Formulas give the total alone.** How find runs a formula's letters
  together, across inline blocks, inline tables and MathML tokens,
  cannot be read from the page. So when any match is in `.katex`, the
  bar says "17 matches", never a place that may be wrong.

The swiftui-pro, typography-designer and macos-design skills were not
installed in this session. The work follows `SWIFTUI-RULES.md`: the count
is a `Text` that appears with no transition, as "Not found" did (§1.1),
with `.lineLimit(1)` (§2.3) in an existing `Theme.Fonts` role (§5.1). The
menu item is disabled, not hidden, when it cannot run, as the HIG asks
of menu items. No type style was added.

**Checks.** No Swift toolchain here: none of this has been compiled, and
CI is the first compiler. The count's fixtures, the same JavaScript as
`FindCountTests`' over the same stand-in DOM, pass in node 22 against
`ccwiki.js`. Tests:
- `ClosedTabsTests`: most recent first, ten kept, an empty tab dropped,
  an app page kept, and a reopened tab starting with its own history as
  the cold start.
- `FindCountTests`: the bar's words and the page's JSON; in
  JavaScriptCore, plain text, folding, a match spanning `<em>`, blocks,
  hidden text, math with and without MathML, a code block, and the place
  after a selection.

**To check on a Mac:**
- ⌘W on a tab, then ⌘Z: the tab comes back in the same window, on its
  page, at its heading, with Back working. The same after closing the
  last window, from the menu bar alone. Edit ▸ Undo Close Tab should be
  enabled at once after the close: the menu reads `AppModel` by
  observation, as Relaunch to Update does.
- ⌘Z reaching Undo Close Tab past the disabled Undo. If AppKit stops at
  the first item with the key equivalent, ⌘Z does nothing and the menu
  item still works.
- In the find field, the palettes, a sheet, the explorer's field and an
  editor: ⌘Z undoes typing, Undo Close Tab is disabled, and ⌘Z with
  nothing typed beeps rather than reopening a tab. Then click the page:
  the item is enabled again.
- Closing a window of several tabs: each tab kept, ⌘Z bringing them back
  one at a time.
- The find bar: "3 of 17" stepping with ⌘G and ⇧⌘G and wrapping, "No
  matches", and the count not jittering from "3 of 17" to "4 of 17".
- A page with pseudocode, searching a word in its math (`Enc`):
  WebKit's own stepping should visit as many matches as "N matches"
  says, MathML included. If it visits fewer, the count should stop
  reading `.katex-mathml`.
- The count's cost on Learning with Errors, the longest page: it calls
  `getComputedStyle` on every element, once per find.

**Left:**
- No screenshot step for the find bar's count or for Undo Close Tab.
- Find on Page's count is not shown for a search hit that lands on its
  match (`findFirst`), which opens no find bar.

## 2026-10-27 — After 0.1.4: three checks the deletions took, put back

A review of `claude/after-0.1.4-cleanup` found three checks that went
with the copies, though none needed a copy. Each is back, held to the
current code, in a commit of its own, and the entry below now says so.

- **The review's order.** On each of the 8 table-change reviews, both of
  RenderMemoTests' reviewers take `mayChangeKatexTable`'s eager branch
  and run the same lines, so comparing them held nothing about the order
  the two texts render in. `21df5d7`'s copy had held it.
  `reviewTableChanges` now pins it on one review: the old text's
  `$\baz$` renders as an error, in `#cc0000`, before the new text's
  `\gdef\baz{N}` runs, and the new text's renders `N`. In node, both
  checks pass as the file is and fail with the line flipped to render
  the new text first. render-pipeline.md §3 says what each comparison
  holds.
- **The search rows.** `expectLegacy` held every row to `Legacy.row`,
  which built each column from the page, as `SearchIndex.write` binds
  it. With the copy gone, rows were only compared index to index, both
  written by the same code: a row that lost a heading's text or a
  reference's display title would have passed. `expectedRows` is that
  spec again. `expectBuilt` checks it after a full, partial, no-op and
  rebuild sync on the hazard clone (the rebuild with no fingerprints)
  and after the corpus syncs, and both S2 tests hold the triggers file
  to it.
- **The first H1 on the corpus.** Only the 17 scope fixtures held
  `firstH1Line`'s own fence walk to the path that reads every heading.
  That path is still in `PreviewExcerpt`, behind a CR or a `%%`, so the
  new `scopesOnCorpus` makes it the oracle: an unpaired `%%` on a line
  after the body sends `scope` down it and adds one line, which the test
  drops. A body with a `%%`, read by byte, or a lone CR at its end, which
  the `\n` would make a CR LF, takes that path already and is skipped.

That makes 1,237 tests. On CI, the corpus checks give back a few seconds
of what the deletions saved: efficiency.md §5 has 825 ms for every
whole-page scope read the slow way, and `expectedRows` reads every
page's headings, about 320 ms in debug, four times.

**Checks.** No Swift toolchain here, so CI is the first compiler. Each
edit was read again for symbols, labels, access, isolation and `#expect`
comments, and `expectBuilt`'s and `scope(of:anchor:)`'s callers were
grepped. The review's values ran in node on the vendored scripts, as the
file is and flipped. The wiki was not on this machine, so the new
`scopesOnCorpus` has not run: at `3fa8959` the old one held the fast
path to `Legacy.scope`, whose whole-page branch is the path it reads
now, and CI passed.

The swiftui-pro, typography-designer and macos-design skills were not
installed in this session. No view changed.

## 2026-10-27 — After 0.1.4: the copies kept for one release, deleted

The efficiency pass kept a copy of every function it replaced, and some
switches in the app that only its tests used, for one release
([efficiency.md](plans/efficiency.md) §2.1 rule 1, §4.3). v0.1.4 shipped
with them, so they go, on `claude/after-0.1.4-cleanup` from `3fa8959`, one
commit per area. No reader will notice, so CHANGELOG.md is unchanged.

**What went, and what each test holds the code to now:**
- **The load path.** `Legacy/LegacyWiki.swift` (`enum Legacy`, L's copies)
  and `Legacy/LegacyBacklinks.swift` (`LegacyD1`, M0's `46685be` path).
  LoadEquivalenceCorpusTests keeps L3, L4 and L6, which compare the app
  with itself. L5's scope fixtures now carry the text a whole page's card
  reads, worked out by hand, and on the corpus a whole page's scope is
  held to the one reading every heading gives. IncrementalCorpusTests
  loses its third report, backlinks at `46685be` against `21df5d7`, and
  the line-end A/B, which only decided L1's form. BacklinkMentionTests
  counts each target's linking pages from the links, in place of
  `Legacy.backlinkMap`. `MarkdownLinkParser.links(in:)` parsed its own
  inputs only for L2's test; its tests now call `LinkParse.links(in:)`,
  which the app runs.
- **Search.** `SearchEquivalenceTests.Legacy`. A sync's rankers and rows,
  full, partial, a no-op or a rebuild, are held to the ones its pages
  make, each row column by column as `SearchIndex.write` binds it; a
  ranker handed outlines or names to one that works them out; and the
  rows `'rebuild'` writes to the rows the triggers insert.
- **Derivation.** `Engine.Loop`, `legacyRun`, `result(of:…dense:)`, the
  Engine's `steps`, `defaultSteps` and `establishing`, which only the old
  loop read, and `prefilter:` on `implying`, `completions`, `chainExists`
  and `isDerivable`. DerivationEquivalenceTests holds one run for both
  settings to a run for each and keeps the Horn closure check, X3 and the
  quote cases; X2's per-citation comparison and X4's sweep go.
  DerivationTests' `loopsAgree` becomes `closuresAgree`, and
  `prefilterAgrees` goes. The golden file is unchanged.
- **The renderer.** `Fixtures/legacy/ccwiki-markdown.js`. The review tests
  hold the lazy review to the one that renders every block, which
  `mayChangeKatexTable` asks for when the table holds a name with an `@`
  (`\every@block`, which no formula reads). On the 8 table-change
  reviews both render every block by the same lines, so one review's
  values hold the order, the old text's first. In node, on the vendored
  scripts, that review equals both the lazy one and `21df5d7`'s on the 15
  hazards and the 8 table-change reviews, renders the same blocks as
  `21df5d7`'s, and leaves the same table. The memo's tests against KaTeX
  itself and the copy area's are unchanged.
- **The app model and windows.** AppModelObservationTests' copy of
  `explorerQuestion` (U3's sweep now counts what `canExplore` offers) and
  WindowObservationTests' `legacyRequest` (a kept overlay is held to one
  built afresh). `Job.duration`, unread since W3.

**Kept on purpose.** `CurationQuote.contains(_:section:in:)`: no app code
calls it since X2, but it is the quote rule's one-call form, which
CurationQuoteTests, `Fixtures/quote-cases.json` and the reference engine
name. M0's two load reports, RenderCorpusTests and CI's "Load and render
timings, measured alone" step, FixesWikiparseTests, and every fixture test
with explicit values.

**Numbers.** 4,080 lines deleted and 358 added in code and tests, 186 and
33 of them in Sources. 1,246 tests become 1,237: six of
LoadEquivalenceCorpusTests', IncrementalCorpusTests' backlinks at
`46685be`, DerivationEquivalenceTests' `quotesParsedOnce` and
DerivationTests' `prefilterAgrees`. The others were rewritten, not removed.

**CI time, estimated from efficiency.md §5's figures, not yet measured:**
- X4's sweep: about 190 s of CPU (171.5 s without the prefilter and 20.2 s
  with it, summed over tasks).
- The old loop in X1 and X5's sweep: about 15 s of CPU. The sweep that
  stays, the current loop alone, costs a second or two.
- M0's `46685be` backlinks: six copies five times over, about 35 s each
  time `IncrementalCorpusTests` runs, which is twice on a pull request:
  once in `make test-corpus`, once alone. The A/B line: about 2 s each.
- L's corpus comparisons and BacklinkMentionTests' copy: about 13 s.
  Search's copy, built six times on the corpus: about 5 s.
- The renderer: none. The eager review costs what `21df5d7`'s did.

In all, about 4.5 to 5 minutes of CPU per pull request run. On the clock,
the "measured alone" step should be about 35 s shorter. The corpus step,
where the sweeps held the cooperative threads beside every other suite,
should be one to two minutes shorter.

**Checks.** No Swift toolchain here, so none of this is compiled: CI is the
first compiler. Every edit was read again for symbols, labels, access,
isolation and `#expect` comments, and every caller of what changed or went
was grepped across Sources and Tests. The review oracle ran in node. The
L5 fixtures' expected text, and the one that rests on `# [[]]` having
no plain text, were worked out by hand from `scope(of:anchor:)`'s rules.

The swiftui-pro, typography-designer and macos-design skills were not
installed in this session. No view changed, so nothing needs `make shots`.

## 2026-10-20 — 0.1.4: the tag found no notes

`v0.1.4` was tagged on `910b422`, main's head after #14, and `release.yml`
failed at `make release-notes`: CHANGELOG.md had everything since 0.1.3
queued under `0.2.0 — unreleased` and `0.3.0 — unreleased` and no
`## 0.1.4` section, so `make package` refused it, as designed (see the
2026-09-27 entry). The release ships both plans under the one number the
maintainer chose.

The two unreleased sections are now one, `## 0.1.4 — 2026-10-20`: the
0.3.0 features, then the 0.2.0 features, then the 0.3.0 Fixes list, with
no line of prose changed. `make release-notes VERSION=0.1.4` cuts the whole
section into `dist/RELEASE_NOTES.md`, and the changelog test still finds
the file newest first.

Still by hand, after the PR merges: move the tag to the merge commit and
push it, which runs `release.yml` again. Re-running the failed run cannot
work, since it checks out `910b422`, which has no 0.1.4 section.

    git fetch origin && git tag -f v0.1.4 origin/main && git push -f origin v0.1.4

## 2026-10-20 — Three reading features

The efficiency plan's second PR, on `claude/reading-features`, from
`claude/efficiency`'s head (`d1797ac`). Three of the product analysis's top
five ([efficiency.md](plans/efficiency.md) §3), chosen for what they give a
reader and for how much of them CI can check:

- **Backlinks that land on the mention (F1).** The Backlinks tab groups its
  rows by the linking page's kind: Mentioned in, then Reductions and
  Barriers, then References, each under a header with a count that opens
  and closes it. A row still shows the line that mentions the page. A page
  that mentions it on several lines adds "N mentions", which lists every
  line; about 505 such lines were hidden before. A click on the title or a
  line opens the linking page scrolled to that line's block, outlined for a
  moment. ⌘-click and Open in New Tab land there too.
- **Section links (F2).** A right-click under a heading, or on an outline
  heading, copies the section three ways: its cryptology.city URL, a
  `[[stem#Heading]]` wikilink that resolves back to it, and a
  `ccwiki://…#id` link that opens CCwiki there from another app
  (`ccwiki-dev://` from CCwiki Dev). An outline heading also opens its
  section in a new tab or window.
- **Saved pages (F3).** Wiki ▸ Save Page (⌘D) keeps the page in a Saved
  section at the top of the sidebar, the same in every window and kept
  between launches. Wiki ▸ Saved Pages lists them for the keyboard. Save
  Section, the last item of F2's group, keeps a section, which reads as
  its page's title over "§ Heading". After a pull, a saved page whose file
  went is found by its title. If it cannot be, it stays, dimmed, as "No
  longer in the wiki", and a click searches for it. A saved section whose
  heading was renamed or removed reads "no longer on the page", and opens
  the page at its top.

**How it was built.** Two tracks over disjoint files, F (F1, F2) and G
(F3), each built, then reviewed and fixed on its own branch. They merged
without a conflict, F then G. Save Section needs both, so it is the
integrator's one commit after the merges.
- **F1.** `WikiIndex.Backlink` keeps every distinct line that links to the
  target (`mentions`), as slices of the body, so a load still copies
  nothing for them. `mentions[0]` is L3's `line`, so ReferenceRanker,
  search and the sidebar's Cited by read what they read before. A click
  counts the line ends before the mention with L1's `MarkdownLineEnd`, maps
  that body line through a new body form of `SourceLineMap`, and asks
  `WebController` to reveal the rendered line once its page has rendered,
  with the editor preview's `revealSourceLines`. No JavaScript changed. A
  new tab or window carries the line as it carries a search's `find`.
- **F2.** `WikiIndex.wikilink(toSection:text:onPage:)` names the page by
  its stem, else its path, and the section by its heading, else its id,
  and offers only a form that `resolve` takes back to the section.
  `CCwikiURL.external(page:anchor:channel:)` writes the link in the scheme
  of the build it was copied from. Outline rows became equatable leaves,
  so a scroll that moves the highlight does not resolve every wikilink
  again.
- **F3.** A pure `SavedPages` value, kept as JSON in the user defaults
  and held once by `AppModel`, reconciled with each load in the step that
  installs the new index. A missing page is looked up as `[[title]]`
  resolves it, a whole page only, and then as the one page with exactly
  that title.
- **Save Section.** An entry keeps the section's heading in an optional
  `sectionTitle`, so a list saved before reads unchanged.
  `ReaderContextTarget.saveSectionItem(outline:isSaved:)` builds the page
  menu's item, and the outline's menu reads the saved state from the
  model, so a save from anywhere retitles it Remove Section from Saved.
  The page's title, its first heading at level 1, has none: Save Page
  covers it.

**Review.** F's review found six problems, fixed in four commits:
- a row with several mentions had lost its first line, on 428 of 2,474
  rows;
- on a page no prose mentions, all its groups started closed, on 181 of
  818 targets, and now the first opens;
- hiding the inspector forgot the groups, which now live in the window's
  session;
- an open "N mentions" came along to the next page, so each page's list
  now starts fresh;
- a mention clicked, then another page opened at once, outlined a block
  of that other page;
- another page's render could use a reveal up, and the mention's page
  opened at its top. A reveal now waits for its own page's render.

G's review found nine. Six were fixed in five commits:
- a renamed page with no alias for its old title read as missing. The
  one page with exactly that title now finds 43 of the wiki's 51 renames,
  where the link alone found 25, and no wrong page;
- a stored title with a `#` could point at a section of another page;
- the keyboard and VoiceOver could not reorder the list, so each row has
  Move Up and Move Down;
- nothing listed the saved pages for the keyboard, so Wiki ▸ Saved Pages
  does;
- Saved opened again in every new window, and its state is now app-wide;
- no test loaded a real model, and `SavedPagesModelTests` now does.

Two of G's findings were the plan's text and design-system.md's, fixed
here. The last is the shots.

A review of the integrated branch found six more, all fixed:
- Save Section under the page's title saved the page a second time. The
  title, the first heading at level 1, now has none. A later level-1
  heading keeps it: 63 pages have 110, such as LWE's Attacks;
- after a pull, a saved section was never looked up on its page, so a
  renamed heading kept its old name and opened the page at its top with
  nothing said. It is now found by its id or its heading, or reads "no
  longer on the page";
- four were the docs': this entry left three checks off the Mac list,
  and misnamed the backlinks oracle; reader-comforts.md's state table
  missed what the features added to the session; and the Welcome page
  had no ⌘D.

Where each build departed from the plan, and why, is in the plan's "As
built" note under each feature. The swiftui-pro, typography-designer
and macos-design skills were not installed in any of these sessions.
The tracks followed SWIFTUI-RULES.md and used only existing
`Theme.Fonts` roles; no type style was added.

**Tests.** None of this has been compiled: there is no Swift toolchain
here, and CI is the first compiler.
- BacklinkMentionTests covers mentions, code, markdown links, the landing
  on LF, CR LF and a lone CR and past the relation-meta splice, a new
  window's line, and the groups. On the corpus, every target's linking
  pages and first lines equal `Legacy.backlinkMap(of:)`'s (L's copy at
  21df5d7, Legacy/LegacyWiki.swift). The mentions equal the distinct
  (source, target, line) triples. The body's line map equals the file's
  on every line of every page.
- SectionLinkCorpusTests checks every heading of every page: the site
  fragment is the id, the wikilink resolves to the section, and the CCwiki
  link reads back from both channels.
- ReaderContextMenuTests covers the section group and Save Section.
- SavedPagesTests and SavedPagesModelTests cover the list, its JSON, a
  section's heading, and reconciliation (a rename, a deletion, an exact
  title, a `#` in a title, a section following its page, a heading
  recased, renamed or removed, a duplicate heading's id losing its `-1`).
  A model load writes the reconciled list back.

**To check on a Mac** (`make shots` has no step for these yet):
- the grouped Backlinks tab, a row with several mentions closed and open,
  and key exchange's tab opening on its Reductions and Barriers rows;
- a landing, and a quick mention click followed by another page landing
  nowhere stray;
- ⌥⌘I keeping the groups' state;
- the section group and Save Section in the page's menu and the outline's,
  none under the page's title, and a link copied from CCwiki Dev opening
  Dev;
- Save Section from the page's menu, then a right-click on the same
  heading in the Outline: it reads Remove Section from Saved, in this
  window and another. The outline's row is an equatable leaf, so this
  relies on Observation reaching it through `.equatable()`;
- a saved section's Saved row: the page's title over "§ Heading";
- VoiceOver reading a section row's "§" as "section". If it does not,
  give a section's row an `.accessibilityLabel` of the page's title, then
  "section" and `entry.sectionName`;
- dragging a Saved row, which is a plain button, Move Up and Move Down,
  and the VoiceOver actions;
- Wiki ▸ Saved Pages with a missing page;
- a saved section whose heading a pull renamed: its row's dimmed "§
  Heading — no longer on the page", and a click opening the page at its
  top;
- closing Saved in one window closing it in every window, and its staying
  closed after a relaunch.

**Left:**
- Screenshot steps for the grouped pane, a landing and the Saved section.
  A `save:` step must remove in its teardown only an entry it added.
- `WebController.pendingFind` has the race the reveal had. It predates
  F1, and the same rule would fix it.
- The Backlinks tab's groups are kept per window, not between launches.
- A renamed page whose title changed with its file name is not found.
  That is 8 of the wiki's 51 renames.

## 2026-10-20 — An efficiency pass, measured first

On CI, a load's backlinks phase went from 680 to 1,605 ms between D1
(`46685be`) and `main` (`21df5d7`), on the same wiki. Six read-only
analyses of `main` looked for why, and for what else goes to waste, one
each on the load, search, the renderer, derivations, the UI and the
product. They ported the hot loops to Python, ran the real renderer in
node and SQLite in C, on the 877-page wiki at `ab81f02`. There is no Swift
toolchain here, so every Swift time is CI's and everything else about
Swift is a count. They found:

- **A likely cause:** the line-end predicate became a key path called
  3.67 M times per load, which is slow in a debug build. An inference
  until M0 runs.
- **Work thrown away:** contexts for 2,492 backlinks when at most 44 are
  shown, each page's links parsed three times, 3,447 resolves for 972
  distinct links, and 595,770 derivation step visits of which 2,982 reach
  the rule check.
- **Waiting for nothing:** the first page waited for the search sync,
  which nothing it renders reads.
- **Rendering again:** KaTeX typesets every formula again on every
  re-render, and the review renders 12,748 blocks to show 3,512.
- **Observation fan-out:** every git progress line re-evaluated every
  window's root view, and the explorer computed its suggestions 11 times
  per keystroke.

**The plan** is [efficiency.md](plans/efficiency.md). A critic read the
first draft against the code; its 16 corrections and 3 missing items are
in, and the plan overruled it on X3 with evidence (the six DerivationTests
calls exist, and `derivedBarriers` has ten read sites, not seven). A
review of the plan then found one blocking defect and six minor ones, all
fixed. The blocking one: M0's backlinks copy called today's `resolve`, so
it could never contradict the plan's cause. The copy now carries the
whole `46685be` path, with each of `21df5d7`'s four changes behind its own
switch. The rule for every item: the code it replaces stays where a test
can run it, and the track's tests compare the two exactly, over the whole
corpus on CI and on fixtures for what the corpus lacks. No test asserts a
time.

**Phase 0 (M0)** measures and changes no app code. Each load phase is its
own fastest of 5, and the report names the wiki commit and the Swift
version. The `46685be` copy (`LegacyD1.D1Backlinks`) is timed six ways in
one process beside `backlinkMap()`. There are lines for four ways of
finding line ends, the parts of a load, the explorer's queries and a ⌘O
keystroke, and the counts the ports gave. `RenderCorpusTests` renders the
wiki and a review in JavaScriptCore with the real KaTeX, in both
re-render orders. A CI step, "Load and render timings, measured alone",
runs on pull requests, `main` and manual runs. Its review found one
blocking defect (the review timing parsed the macro table twice, which
would have hidden J's memo) and three minor ones (a render test that
passed when nothing rendered, the copy's tables not built from the
index's file list, two `enum Legacy`). All four were fixed.

**The six tracks**, each built on its own branch from `21df5d7`, one
commit per item, then reviewed and fixed:

- **L, the load path** (LoadEquivalenceCorpusTests, against
  `Legacy/LegacyWiki.swift`):
  - L1, line ends found by scanning UTF-8 bytes: CodeMask and `headings()`
    equal the copies on every page, and on CR, CR LF and combining-mark
    fixtures.
  - L2, each page's links parsed once: `outgoingLinks` and the render's
    link list equal the copies'.
  - L3, a backlink's context built only when shown: each target's sources
    and contexts equal the copy's, in order.
  - L4, each distinct link resolved once per sweep: every remembered
    target equals `resolve`.
  - L5, a page card's scan stopped at its first H1: `scope` and every card
    equal the copies' for every anchor of every page.
  - L6, each section card built once per load: every heading's card, asked
    twice, equals `sectionCard`.

  Review: two minor findings. The second `enum Legacy` had already gone
  with M0's `LegacyD1`. L2's test compared the new markdown-link code with
  itself, so `MarkdownLinkParser.links(in:)` keeps its own parse again.
- **S, search** (SearchEquivalenceTests, its copies nested in it; both
  rankers, every row and every outline after full, partial and no-op
  syncs):
  - S1, headings parsed once per page in a full sync: 877 `headings()`
    calls instead of 1,324.
  - S2, the full rewrite through FTS5's `'rebuild'`: every answer equals a
    fresh build's and one built through the triggers, and
    `integrity-check` passes.
  - S3, each citing page named once, with the concept ranker's names: 6,781
    `Name` inits instead of 13,495.
  - S4, the concept ranker built from outlines kept in the rows, schema
    version 4: a no-op sync parses no page.

  Review: no findings.
- **X, derivation** (DerivationEquivalenceTests, and DerivationTests on a
  new every-rule fixture; the old loop stays in production as
  `Engine.Loop.legacy`):
  - X1, R13's flags worked out once per step: every closure equals the
    old loop's.
  - X2, each quoted page parsed once: `missingQuotes` equals a parse per
    citation.
  - X3, the unread `.all` link table and stored `derivedBarriers` dropped,
    and `unstatedSteps` carried on each link: every inspector row equals
    its proof's counts.
  - X4, a plain Horn prefilter: `implying`, `completions`, `chainExists`
    and `isDerivable` give the same with it and without.
  - X5, only the steps a new fact can wake visited, and phases that add
    nothing skipped: 2,991 step visits instead of 595,770 in the port, and
    every closure equals the old loop's, refusals included.

  The golden file is unchanged. Review: one minor finding, the old loop
  sharing X5's read-back; it now reads back as `21df5d7` did.
- **J, the renderer's JavaScript** (RenderMemoTests, against the vendored
  KaTeX and `Fixtures/legacy/ccwiki-markdown.js`):
  - J1, KaTeX's HTML remembered per formula in each web view, 1,000
    formulas, the least recently used going first: every formula of every
    page, twice through the memo, equals KaTeX behind the old patch.
  - J2, a review block rendered only when an entry shows it: the entries
    equal the old file's on 15 hazards, on seven reviews whose formulas
    change KaTeX's table, and on four edits to every page.
  - J3, the render time the page reports, logged.

  Review: three minor findings, each a way KaTeX's shared table changes
  under the memo or the lazy review. The builder found a fourth (formulas
  that set `\@eqnsw`). Four commits fixed them; output stays
  byte-identical in node on the whole wiki.
- **U, the app model and main window** (AppModelObservationTests, which
  constructs a real `AppModel`, as W's suite does; no test did before):
  - U1, the page rendered before the search index is written: a query
    typed during a load is answered from the index the load wrote.
  - U2, ⌘O's list sorted once, and only when a switcher is up: a load with
    none up sorts nothing.
  - U3, Explore From Here offered without reading the explorer's
    question: `canExplore` equals a copy of the old `explorerQuestion` on
    the fixture and the real manifest.
  - U4, a sync's progress lines kept out of `syncState`: its readers are
    told once per phase, never per line.
  - U5, the sidebar's Cited by rows as equatable views, checked by
    `make shots`.

  Review: one finding, an error in the builder's report, not the code.
- **W, the other windows** (WindowObservationTests):
  - W1, the explorer's suggestions computed once per evaluation: 595 fuzzy
    matches per keystroke instead of 6,545 (RelationObjectMatcherTests
    and `make shots`).
  - W2, the editor's `saveState` assigned only when it changes: a second
    keystroke tells its readers nothing, and a probe prints whether this
    toolchain notifies on an equal value.
  - W3, the job's transcript and elapsed time as views of their own,
    checked by `make shots`.
  - W4, the editor preview's overlaid index kept between renders: each
    request equals one built the `21df5d7` way.

  Review: one blocking finding, W4's key (the whole review, which every
  autosave replaces; now the pages it adds), and one minor (a review job's
  clock ticked forever; now it ticks only while a process runs). Both
  fixed.

Where the builds departed from the plan, and why, is in the plan's "As
built" note under each track. The swiftui-pro, typography-designer and
macos-design skills were not installed in any of these sessions; the
tracks followed SWIFTUI-RULES.md and the existing `Theme` fonts, and no
type style changed.

**The merge.** `claude/efficiency` holds the plan, M0 and the six tracks,
merged in that order, the tracks as L, S, X, J, U, W, each without a
conflict. The shared docs follow the code: search.md (schema version 4),
architecture.md §3 and reader-comforts.md §4.1 (U1's load order),
corrections.md §7.4 (`PreviewOverlay`), render-pipeline.md (the memo's
rules, `\tag` included), and CHANGELOG 0.3.0 for what a reader will
notice.

**CI, first time together.** The app compiled; the tests did not, at one
line (an `#expect` comment made of two literals joined with `+`, which
`Comment` does not take). Then the corpus step failed one test,
`isAuthenticatedCaches`: a fake `gh` that answers at once was not heard
within `GitHubAuth.deadline`'s 15 s, because the new equivalence suites
held every cooperative thread. That test took 74 s at the baseline and
155 s there, and the git publishing tests went from about 90 to 175 s.
The deadline became a task-local, and CI went green on `e17ca99`: 1,201
tests, in both runs.

**An integration review** of the merged tree read it five ways (Sources
compiling together, Tests compiling and passing, the run on CI, what a
reader sees, and whether the equivalence claims hold) and found 7
findings; a skeptic for each confirmed 6. A fixer fixed all six, a
review of the fixes found four more, and three of those were fixed in
code:
- the derivation sweeps queued every job at once and held every thread
  (now `fewAtATime`, one task fewer than the cores, for all three sweeps);
- `GitHubAuth.deadline` and `Tripwire.deadline` are task-locals that the
  tests whose `gh` answers at once scope long, Approve's tests included;
- the sidebar's Cited by rows had become selectable: `.selectionDisabled()`
  inside an `.equatable()` row never reaches the list, so it sits outside;
- a remembered formula did not delete `\df@tag` as KaTeX does, so after a
  `\tag` the copy area's `JSON.stringify` could throw and a page failed
  to render; a hit now deletes it, and a `\tag` formula is never kept;
- the lazy review now renders every block when a formula names `\tag`;
- two of the memo's corpus tests checked the wiki's content rather than
  the code, and would have failed on an ordinary wiki edit.

The maintainer's review of `d1797ac` noted failures older than this pass:
the macros page's copy area read the live table, into which KaTeX writes
token lists that point back at themselves (after a `\nonumber`, a
`\notag` or a page's `\gdef`), so its `JSON.stringify` threw and the page
failed to render from then on. `ccwiki.js` now keeps the table as sent
(`sentMacros`) for the copy area, Copy LaTeX (no macros) and pseudocode's
expansion, and `tagLeftForTheCopyArea` covers all four cases; it failed
on three of them before the change.

**Results** (efficiency.md §5, measured alone, debug build, the same
wiki, before → the six tracks in two runs):
- §1.3's cause is confirmed: CodeMask's line ends by key path cost
  +946.6 ms of the +1,073.9 ms. L1 keeps the byte scan (14–18 ms against
  300–360 ms for the key path).
- A load in memory: 5,628 → 1,258–1,414 ms. Backlinks 1,914 → 253–279 ms,
  previews 2,518 → 554–664 ms, derivation 727 → 114–117 ms. An update
  after a one-page edit: 5,202 → 1,248–1,433 ms.
- Search sync as a no-op: 1,708 → 177–198 ms; in full into a fresh file:
  5,527 → 949–1,117 ms.
- The explorer: answers 206–487 ms → about 6 ms; implied-by for `nizk`,
  idealised models on, 2,427 → 97–103 ms.
- A page rendered again right after itself: 2,152 → 1,061–1,154 ms for
  the corpus (LWE 46 → 17 ms). The review of a one-line edit to every
  page: 4,727 → 3,020–3,549 ms.
- `plainText` over every backlink's line rose from 114.5 to 210–285 ms on
  unchanged code; no load runs it any more, and it is not explained.

**Left:**

- `make shots` on a Mac, for U and W.
- The reading features F1–F3, on `claude/reading-features`.

## 2026-10-16 — Lease recovery from recorded attempts, after the maintainer's review

The maintainer found, with real git, that `Publisher.leaseRecovery` took
any commit in the local branch's reflog as CCwiki's own. The reflog holds
the job's base, so a branch someone else created at the base after the job
took its name was force-updated by the retry, and the pull request lookup
could then adopt their pull request. Their follow-up found that the first
push still leased on `pushedCommit` wherever the target now was: after a
Dev build's target override moved to a fork whose `fix/page` happened to
be at that commit, the first push succeeded and overwrote it, and the
scoped recovery never ran. An old record's unscoped commits were also
recorded as attempts for whatever the target was now.

- **Attempts, not the reflog.** Before each send, the first and a retry
  after a rename alike, the job records a `PushAttempt` (the target's
  repository, the branch it is sent to, the commit) in its persisted
  record. Attempts are never dropped.
- **The confirmed push says where it went.** A confirmed push is kept as
  `confirmedPush`, a `PushAttempt`, with `pushedCommit` set with it for
  the banner and Discard (`Job.setConfirmedPush`). The first send leases
  on it only when it went to this repository and branch
  (`Publisher.initialLease`), and on absence otherwise, so a branch
  already there is refused and recovery decides.
- **Recovery.** A refused lease retries only when GitHub's tip is a
  recorded attempt for that very repository and branch (the confirmed
  push there is one). Otherwise the job refuses if its confirmed push went
  to that repository and branch, and takes the next free name if not.
  `GitService.reflog` is gone.
- **A lost reply** is still recovered, from the attempt, in the same
  launch and across a relaunch.
- **Old records authorize nothing.** A record with no attempts and no
  `confirmedPush`, only a `pushingCommit` or a `pushedCommit`, cannot say
  where that push went (`Job.hasPushWithoutDestination`). Nothing is
  invented for it: its next Approve leases on absence, and a branch
  already there, even its own lost push, is renamed from, never pushed
  over; the transcript says "CCwiki cannot tell where this job's earlier
  push went, so it leaves fix/x on GitHub as it is and uses fix/x-2."
  Only Dev builds wrote such records.
- **Tests,** with real git and bare origins, and a second bare repository
  standing in for a fork with its own `PublishTarget`: a branch someone
  made at the base, and one at a commit in the reflog, are renamed from
  and left untouched; a push confirmed on the origin, then Approve to a
  fork whose `fix/page` is at that commit, renames and leaves both alone;
  an attempt or a confirmed push for another branch or repository
  authorizes nothing; an old record is renamed from, after a change of
  target and on its own lost push; a lost reply is retried in the same
  launch and after a relaunch; with nothing changed, the next push leases
  on the confirmed one. Pure tests cover `initialLease`, `leaseRecovery`,
  and records with and without `confirmedPush`.

## 2026-10-16 — #11 inside #12, and round 2 of the bug hunt

**#11 and #12 together.** On re-review the maintainer found that #12 could
not take #11's fixes by a plain merge: `git merge-tree` reported 30
conflicted files. `claude/batch-preview`, #12's base, took the tree of
#11's reviewed head (f71a094, which includes main's #9 and #10), and the
merge into #12 against that base conflicted in 14 files. They were
resolved keeping both sides:

- **Approve.** `JobCenter.ShownReview` carries the snapshot on screen, so
  Publisher commits the reviewed tree and digest (#11), and refuses a
  warning the click did not see (#12).
- **The snapshot.** The worktree checks run before any git (#12). The mode
  check, which takes links and gitlinks as binary, reads
  `diff --raw <base> <tree>`, the same immutable tree as the rest (#11).
- **The tripwire.** Only the job's own branch in the target repository
  completes a job (#11), and branches the job center still knows after
  Clear Finished are other jobs' (#12). Its notice no longer says the job
  waits for review: a job whose agent fails or changes nothing does not.
- **The curation.** The audit's rules, with R13's `metBy`. The golden file,
  curation-review.md and every count in the plans were regenerated from
  the merged reference engine, not taken from either side: 999 default
  derived pairs (the audit gave 998: R13 lets single-server symmetric PIR
  reach COM and MPC through DMO00's malicious OT, as the audit's curation
  intends), 19 weakened only, 84 golden queries, 117 of 117 quotes. Three
  of R13's golden queries now carry Kil88's weakened conclusion. The wiki
  asks' counts were measured again on the merged engine.

A review of the merge, in six lenses with skeptics, confirmed 16 findings,
all fixed: a test call that #11's `stagedModes(in:base:tree:)` broke, the
tripwire's sentence, two missing tests (the tripwire's pull-request filter
after Clear Finished; Approve sending only the tree its click saw), and
stale plans. #11 then landed, and main joined the branch with no change to
its tree.

**Round 2 of the bug hunt.** Five targeted finders, on the site's rendering
and lint, the relation line, the tripwire, gh sign-in and installation, and
the remaining UI, with skeptics, confirmed 33 findings: 4 major and 29
minor. 28 were fixed in six file-disjoint groups, each reviewed and fixed
again; a second pass applied the follow-ups the fixers left across groups;
and a final review of round 2 on the integrated tree, in seven lenses,
confirmed 11 more findings, all fixed. CI on round 2 alone was green. What
changed:

- **gh sign-in.** github.com alone is asked, and the probe is
  `gh api user`, which needs a token, so another host's expired token, an
  account only on another host, or a GitHub outage no longer reads as
  signed in or out: unreachable is its own state, shown as Offline. The
  cache is task-local, so a test owns its own. The clone's credential
  helper follows a moved gh, and only gh's own helpers are replaced, so a
  helper the user set beside it is kept.
- **DiffGuard.** A regenerated relations.json is decoded and compared with
  every changed page, with the base's records, and with the "Participates
  in" sections the new records change. A changed region must have the
  generator's exact layout. Frontmatter keys and `type:` are read as
  js-yaml reads them.
- **Frontmatter.** Comments, quoted block items, values over several lines,
  and flow lists over several lines (blank lines, escaped breaks, a closing
  `]` at the margin) are read as YAML reads them.
- **Rendering, as the site.** Aliased wikilinks in tables, the site's
  typography (link text included), `%% comments %%`, callouts and their
  titles as ofm.ts reads them, `[[page#Heading]]` text, escaped aliases,
  games grouped by `\algname`, tables inside code and rows that only look
  like tables. Swift's heading ids take the page's typography, so search,
  previews and DiffGuard use the page's ids. Folder listings follow the
  site's collation, and `../` links resolve.
- **UI.** ⇧⌘N from the Jobs window, an ingestion asked for with no reader
  open, the Sync Log heading, and one quick switcher at a time.

**Left on purpose:**

- R2-20 to R2-23: a wikilink wrapped inside a list item or blockquote,
  embeds, block references, and reference-style links to wiki pages. No
  page uses them.
- `MarkdownLinkParser.unescape` knows six named entities, not HTML5's
  table.
- DiffGuard keys variant anchors by the page's heading id, while the
  generator slugs without typography. No heading in the wiki is affected.
- Single-tilde strikethrough is not rendered.
- The site's prettyLinks shortens a wikilink alias to its last `/`
  segment (`[[p-poly|P/poly]]` reads "poly" there). The reader keeps the
  alias whole; plans/render-pipeline.md says so.

## 2026-10-15 — Publishing only what was reviewed, after the maintainer's review

The maintainer reviewed PRs #10, #11 and #12 and reproduced two git
mechanisms with real git. Both are fixed here, with an adversarial git
review of each fix:

- **Hooks could change what was published.** `--no-verify` does not turn
  off every hook: a `post-commit` hook could amend HEAD, and the push sent
  HEAD. Every git command Publisher runs now has `-c core.hooksPath=/dev/null`
  and `-c core.fsmonitor=false`. Command-line `-c` beats every config file.
- **The commit is built from the reviewed tree.** The review snapshot now
  records the tree it was taken from (`ReviewSnapshot.tree`).
  `commitReviewed` checks that `write-tree` gives that tree, and that the
  digest of the base-to-tree diff matches. It builds the commit with
  `commit-tree -p <base>`, checks its tree and parent, and moves the branch
  with `update-ref`. The push names that SHA (`<sha>:refs/heads/<branch>`),
  never HEAD.
- **What git reads as the review now matches what it sends.** Git reads the
  review through `--no-replace-objects` and `core.useReplaceRefs=false`, so
  a `refs/replace` object cannot hide a file that push would still send.
  `--ignore-submodules=none` stops a gitlink change from disappearing under
  `diff.ignoreSubmodules`. `--no-follow-tags` keeps a tag out of the push.
  If anything differs, nothing is pushed: the job returns to review with a
  notice.
- **An unrelated pull request no longer completes a job.** The tripwire's
  `opened.first` fallback is gone. Only a PR from the job's own branch, in
  the target repository and not from a fork, counts as this job's. Any
  other new PR is named in a warning, and the job still reaches Awaiting
  Review with its own diff.

On the other PRs:

- **#10:** a replaced PDF has a fresh `PaperRecord.revision`, which keys the
  paper view.
- **#12:** `isWorktree` also requires the admin folder's `commondir` to lead
  to the clone's own `.git`.

The tests use real git with every hook installed, each writing a marker.
They check that none runs, that the committed tree and parent are the
reviewed ones, and that a HEAD moved after the check does not change the
SHA that is pushed.

## 2026-10-15 — The curation, after the maintainer's audit

The maintainer audited 19 of the 42 curation entries for their theorem and
graph encoding, not just their quotations, on PR #9. Their decision was
that new reductions and nodes are upstream wiki asks: CCwiki adds no edge
of its own. Everything else is in the curation:

- **GPSW06** requires decisional BDH in its symmetric prime-order group
  family. It keeps the selective KP-ABE restriction, and still accepts no
  adaptive IBE or BE consumer.
- **BM84's guard** is kept, and its text gives the real reason: the
  recurrence uses the integer order of residues in Z_p^*.
- **Kilian's OT-to-MPC step** concludes static malicious MPC with abort.
  Neither OT guard was loosened. OT-to-COM no longer claims statistical
  hiding and binding outside the OT-hybrid model.
- **DLO24's reverse direction** requires its generic-RSA experiment, with
  preprocessing fixed before the modulus is sampled. RSA ⇒ factoring
  (RSA78) is unchanged.
- **Both PRP-to-PRF conversions** require a superpolynomial domain, which
  LR88 meets. The strong-iPRF refusal stays.
- **BW07's quarantine** now names composite-order cBDH and C3DH on one
  group family.
- **ISIS ⇒ SIS** is quarantined, using a new `direction` on quarantine
  entries in both engines. SIS ⇒ ISIS stays.
- **Entries 1, 24 and 32** state their premises and constructions as the
  audit asked. The only partial item is AMYY25's exact base-hardness
  premise, which needs the paper (wiki ask 20).

Wiki asks 11–21 cover:

- the `dbdh` node;
- selective KP-ABE ⇒ PKE (+41 pairs with ask 5);
- DLOG ⇒ OWF (+32, which brings back CDH ⇒ PRG);
- Haitner's semi-honest ⇒ malicious OT compiler (+33 with ask 4);
- the KP-ABE ⇒ BE construction;
- the wiki-text corrections (BM84, DLO24, BW07, TDP ⇒ NIZK, circular
  evasive LWE, ISIS/SIS).

Each new edge has a mutation case in the reference engine's self-test,
showing the answer it restores. The golden file now has 81 queries and the
curation 47 entries. Both, and plans/curation-review.md (114 of 114
quotes), regenerate byte-for-byte against the wiki at ab81f02.

## 2026-10-13 — A bug hunt across the batch, and its fixes

The three PRs went up in merge order: relations follow-ups (#9), reader
comforts (#10), page corrections (#11). Merging them, as main will be once
they land, needed two code resolutions. Relations follow-ups' quote check
moved into `LoadedLibrary.build` with the rest of the load, as both specs
planned. `CCwikiApp` keeps every branch's focused values. That merge is
`claude/batch-preview`: 947 tests, all 72 golden queries, and 90 of 90
curation quotes found. `git rerere` holds the resolutions for when #9 and
#10 land.

Then a hunt for bugs across the combined code:

- **13 finders:** 10 by subsystem, and 3 by concern (concurrency, safety,
  persistence and restoration).
- **Skeptics** tried to refute each finding: two for critical and major
  ones, one for minor.
- **The result:** 49 found, 47 after removing duplicates, and 45 survived
  (44 confirmed, 1 split). By where the code came from, 19 predate the
  batch, 13 came from corrections, 11 from reader comforts and 1 from
  relations follow-ups.

The fixes are on `claude/bug-hunt-fixes`, built on the batch preview. Eight
fixers worked in parallel on groups of findings that shared no files, each
reviewed for compile safety and behaviour. An integrator then made the
changes that crossed groups, and three more reviews read the whole diff.
The fixes add 79 tests. The ones that matter most:

- **Asset links.** `ccwiki://wiki/asset/..` could open any file or app
  outside `content/`. `CCwikiURL.destination` now refuses `.` and `..`, and
  every open goes through `CCwikiURL.assetFile`, which resolves symbolic
  links and requires the file to be inside `content/`.
- **CRLF pages.** A page with frontmatter and Windows line endings had an
  empty body. That broke rendering, search and backlinks.
- **Macros under a notice.** A page with a notice lost its macros in
  pseudocode, the copy buttons and link previews. The editor preview has a
  notice on almost every page.
- **The tripwire after Clear Finished.** It took CCwiki's own pull request
  for one the agent had opened, while that agent was still running.
- **A redirected `.git`.** The agent can write to its worktree's `.git`.
  `GitService.isWorktree` now checks it points to CCwiki's clone, and back,
  before the hand-over, a snapshot, Review Anyway or Approve runs git there.
- **R13.** A requirement another recorded reduction meets is no longer
  refused, which moves the default derived pairs from 1,022 to 1,024. The
  explorer and the inspector now copy a derived statement with what it
  assumes.
- **The review.** It showed a changed footnote or link definition as "Only
  blank lines changed". Submodules and symbolic links went through without
  a block. A warning that first appeared at Approve was published without
  being asked about.
- **Smaller ones:** Back and Forward within a page, Open Link on web links,
  palette Return during the debounce, an hourly update check, tools
  installed while CCwiki runs, heading anchors against github-slugger,
  `[[index]]`, flush-left YAML lists, and the paper window's host.

**Left on purpose:**

- `GIT_CEILING_DIRECTORIES` hardening;
- Check Again finding newly installed tools;
- polling for the Command Line Tools installer;
- footnote definitions inside a callout in the review;
- markdown-it's typographer changes in heading ids (no heading in the wiki
  has one; resolved on 2026-10-16: the Swift ids now take the page's
  typography);
- a separate DiffGuard message for symbolic links, which get the
  unreadable-page text for now.

**Docs.** CHANGELOG 0.3.0 has a Fixes section for what users of earlier
versions saw. `scripts/derivations_reference.py` no longer fails with
KeyError on today's wiki: a curation requirement names a hypothesis that
Wat09's step no longer has.

## 2026-10-12 — Page corrections and the review step, built

Built on `claude/page-corrections`, from [corrections.md](plans/corrections.md).
The branch starts from `claude/reader-comforts` and merges after it (§11.7).

- **Phase 0** laid the seams: `IngestJob` became `Job`, with a `JobKind` and
  the new states; the job section moved out of `AppModel` into `JobCenter`;
  every new type, view and menu item was declared with a stub body; and the
  `make shots` steps were added.
- **Track A** built the review model, all pure: `ReviewSnapshot`, `LineDiff`,
  `DiffGuard`'s nineteen rules, and `PullRequestDraft`.
- **Track B** built the pipeline: `JobCenter` and `Job`, the sealed
  `AgentInvocation`, the correction runner, `Publisher` (approve, the push
  lease and its recovery, `gh pr create --draft`), `Tripwire`, Restore and
  Review Anyway.
- **Track C** built the reader side: source-line stamps on every rendered
  block, `SourceLineMap`, `CorrectionTarget`, the Describe and Issue sheets,
  `IssueComposer`, and `ccwiki-markdown.js`, the reader's Markdown pipeline
  without the DOM, shared with the review.
- **Track D** built the review in the Jobs window and the editor window.

Each track was built and reviewed in its own worktree. A container restart
killed the first build workflow halfway; the built branches survived on
disk, and a resume workflow reviewed and finished them. Merged here, the four
tracks compiled and passed 868 tests on the first CI run.

A review across the tracks found no compile problems, and two that matter:

- **Restored windows asked too early.** A Jobs or editor window restored at
  launch asked for a snapshot and for GitHub access before CCwiki had found
  git and gh. It cached "gh is not installed" and never loaded the review.
  JobCenter now asks again once the tools are found.
- **The seal leaked.** `claude -p` still loaded the user's own MCP servers,
  allow rules and hooks. A pre-approved GitHub MCP tool would have let an
  agent open a pull request with no approval. Agents now run with
  `--strict-mcp-config` and `--setting-sources project`.

The other fixes from that review:

- A failed, aborted or cancelled agent job keeps its worktree off Left
  Behind while Review Anyway can still take it to review. Prune refuses
  such a worktree.
- Approve refuses while an editor holds text it could not save: a conflict,
  or a failed write. The job center asks again after its own save, so the
  alert's button cannot get around it.
- `gh issue create`, the retry's lookup and the login lookup each have a
  deadline, so a stalled network cannot hold the issue sheet open for good.
- Open an Issue is offered only when the account cannot push, not when gh
  is missing, since an issue needs gh too.
- The relation line under a reduction page's title has its own text. The
  generated-region text sent the reader to the wrong page.
- The review banner says "CCwiki has pushed nothing", because the
  tripwire's notice beneath it may say the agent pushed.
- A library load sets the pages and their commit in one step. A correction
  started during a sync could otherwise read the wrong lines.
- A restored editor redraws its preview when the library loads.
- Restore says when the saved patch is missing.

The docs caught up too: the README, the welcome page, the PLAN tree, the
roadmap, design-system §5, ingestion.md, and corrections.md §4.3, §4.4,
§5.1, §5.4, §6.2, §8 and §15 now describe what was built.

CLAUDE.md asks for the swiftui-pro, typography-designer and macos-design
skills. None is installed in this session, so the tracks followed
SWIFTUI-RULES.md and the surrounding code instead.

**Waits for a Mac:**

- §12.3's check-by-hand list: the Page and Passage menus, restored editor
  windows, ⌘↩ in sheets, and the review at the window's minimum size.
- §13's CLI flags (`--disallowedTools` with its `Bash(git push:*)` rule,
  `--model sonnet`, `--strict-mcp-config`, `--setting-sources project`),
  watched on the first live job. `--setting-sources project` also drops any
  `env` or `apiKeyHelper` in `~/.claude/settings.json`; a `claude` signed in
  that way fails its first job.
- One real correction through Open Draft PR, against a fork with
  `CCWIKI_TARGET_REPO`, before one against the wiki.

## 2026-10-12 — Reader comforts, built

Built on `claude/reader-comforts`, from [reader-comforts.md](plans/reader-comforts.md).

- **Phase 0** laid the seams and passed CI on its own.
- **Track A** split `AppModel` into one app-wide library and one
  `ReaderSession` per window or tab. It was built in four reviewed steps,
  with a review of the whole track at the end.
- **Track B** added the link targets: ⌘-click, middle-click, ⌥⌘-click, and
  the link menu.
- **Track C** added a reference's paper in a window of its own.
- **Track D** made the library load incremental.

The merged branch compiled and passed its 530 tests on the first CI run.

A review across the four tracks found the paper window behind the rest.
Track C wrote it before Track A existed. Restored on its own, it never
loaded the wiki, and Show Reference Page did not bring the reader forward.
It could also resize its window while SwiftUI was still drawing it. All
three are fixed, along with the docs.

**D6 is not built.** D6 would reuse the in-memory indexes between loads. CI
measured a full in-memory rebuild of the 877 pages at about 2.6 s, the
largest parts being previews (1.0 s), backlinks (0.7 s) and the derivation
(0.5 s). That was a debug build beside the other suites, so it says nothing
about §3.2's 300 ms threshold. The release-build command in §3.8 settles it
on a Mac.

**Background tabs wait for a Mac.** `WindowTabbing.joinsInBackground` stays
false, so a "background" tab opens in front until §5's tab checks pass by
eye.

## 2026-10-12 — The next batch, specified; relations follow-ups, built

The maintainer chose three features: correcting a page, reader comforts, and
relations follow-ups. They also settled four forks: all three correction
routes (edit it yourself, describe it to an agent, open an issue); a review
step before anything reaches GitHub, for every job; unmet preconditions stay
refused; a paper's PDF only on request.

**Specs.** Each feature was drafted, reviewed from three sides
(architecture, macOS UX, safety and honesty), revised, and then reconciled
with the other two, which settled the shared files, menus, shortcuts and the
merge order (relations follow-ups, reader comforts, corrections):
[relations-followups.md](plans/relations-followups.md),
[reader-comforts.md](plans/reader-comforts.md),
[corrections.md](plans/corrections.md). The open questions in each took the
recommended answers. The explorer section the relations spec first called
"Corrections CCwiki applied" is "Adjustments", so the word "correction"
means one thing in the app.

**Relations follow-ups, built** on `claude/relations-followups`: a Phase 0
seam, then four tracks in worktrees, each reviewed for compile errors and
behaviour, then fixed.

- **A1:** citations for all 42 curation entries, the generated
  [curation-review.md](plans/curation-review.md), and
  [wiki-asks.md](plans/wiki-asks.md).
- **A2:** decoding for the three fields the asks propose (`reverseClass`,
  `refutedBy`, a barrier `model`), the quote and curated-edge checks, and
  the final golden file.
- **B:** Copy Proof As LaTeX, wiki Markdown and BibTeX.
- **C:** the Adjustments section and the refusal wording.

Integration found two things the per-track reviews could not. A2 and C had
each declared `Derivation.unverifiedCitations`, which broke the build. And
the LaTeX writer never wrote `\item`, which its own tests caught on CI. The
Adjustments trace was also made to defer to a recorded `reverseClass`, a
field A2 added after C was written.

## 2026-10-11 — Why CCwiki came back as 0.1.0, and CCwiki Dev

The maintainer reported two things. After updating to 0.1.1, and again to
0.1.2, a later launch came up as 0.1.0, a version they said "doesn't have the
quick auto updates". And they wanted a build from source to run beside the
installed release without sharing anything with it. The full account is
[plans/update-integrity.md](plans/update-integrity.md).

**The revert is a second copy, almost certainly.** The version shown comes
from the running bundle's own Info.plist, so no cache or preference could
cause it, and clearing folders could not fix it. The investigation was three
web-research tracks and two code and history audits, with an adversarial
checker on every claim.

- The updater only ever replaces the copy that is running. The Dock,
  Spotlight and links open whichever copy LaunchServices picks.
- The release download counters show that no copy ever fetched the `.sig` of
  0.1.2 or 0.1.3. So the copy that keeps coming back has no updater, which
  points at an old `make install` or local build. Before 2dcf6ee, every one
  of those called itself 0.1.0.
- The updater's habit of trashing the old bundle was a weaker suspect.
  LaunchServices refuses to run anything from the Trash, and bookmarks
  resolve by path first. It is fixed anyway.

**What changed:**

- **Builds from source are CCwiki Dev** (`CHANNEL`, default dev). That means
  `com.axhoover.ccwiki.dev`, `build/CCwiki Dev.app`, data under `CCwiki-Dev`,
  the `ccwiki-dev://` scheme, and no updater. Only `make package` and
  `make dist` build the release. `verify-package` checks the packaged
  identity, and CI checks both channels' stamping on every push.
- **The updater** swaps in one step (`renamex_np(RENAME_SWAP)`) and deletes
  the old bundle. It re-registers the new one with LaunchServices. It refuses
  a release the Mac cannot run, and it refuses a copy it could not usefully
  replace before downloading anything.
- **A launch check** (`InstallationCheck`) asks LaunchServices for every copy
  and offers one of three things: open a newer copy, put this copy in
  Applications in place of an older one, or trash the others.
- **Settings → About** shows the running copy's location. Each launch logs
  its version, build and path.
- What's New can no longer be rewound by an older copy.
- Staged web copies are no longer deleted from under another running copy.

**How it was built.** Identity, updater and launch check were three
worktree tracks, each with a compile review and a behaviour review and then
a fixer. The merged result had a further review across all three, from
three angles, and 26 of its 28 findings were fixed. The other two were these
docs. The track reviews caught a blocker: a first launch from Downloads,
running under App Translocation, offered its own original to the Trash. The
combined review caught that an update needing a newer macOS would have
deleted the only copy that could start, and that Replace and Relaunch would
have swapped out a copy that was still open. CI compiled the merged tracks
on the first push (371 tests), and the fixes after it (375). The swiftui-pro, typography-designer and
macos-design skills that CLAUDE.md asks for are not available in this
session, so the alert copy and the About row follow the existing alerts
and rows instead.

**For the maintainer:**

- **Confirmed:** typing "CCwiki" into the maintainer's launcher opened an
  old dev build that had the release's name and bundle id. A dev build is
  now named CCwiki Dev and has its own id, so the launcher lists the two
  apart.
- Old builds made before this change still carry the release's id. Remove
  them with `make clean`, then rebuild. The first launch of 0.2.0 offers to
  deal with any other copy it finds.
- Still unproven on a real Mac: that the check never triggers the Downloads
  privacy prompt, and that an open copy quits when asked.

## 2026-10-10 — The explorer, derived relations and link previews, built

Built on `claude/relations-explorer` in three tracks, each in its own
worktree with compile and behaviour reviews before merging: the engine (a
Swift port of `scripts/derivations_reference.py`: `Derivation*.swift`, with
18 rule tests and a corpus test that replays the 72 golden queries exactly
when `relations.json` and the curation match the golden file's hashes, and
otherwise checks the invariants), link previews (`LinkPreview.swift`,
`PreviewExcerpt.swift`, a hover card in `ccwiki.js`), and the explorer
window with the inspector's derived sections (`RelationsExplorerView`,
`ObjectTokenField`, `ExplorerResult`, `ExplorerWriter`, `PageDerivations`).
The reviews caught an accessibility API that needed an import, explorer rows
that mishandled JLS21's four-way conjunction, and a missing `believed` on a
proposition decoding as "believed false" (which would let a barrier count as
ruling something out); a belief the manifest does not state is now unknown.
Wording follows the lead's ruling on the specs' one disagreement: a one-step
answer is "Recorded in the wiki", a longer chain "Derived by CCwiki from N
recorded reductions". Nothing was compiled here; CI is the compiler.

## 2026-10-10 — The derivation engine, revised after a red team

Two reviewers ran `scripts/derivations_reference.py` against the real
manifest and found unsound derivations the first spec allowed. Every finding
was reproduced with the engine first. All but one were accepted, and
[plans/derivations.md](plans/derivations.md) §11 records each disposition.
The engine, the golden file and the spec were revised together. Nothing was
compiled; this machine is Linux.

**What changed.**

- **The record's nodes are coarser than its theorems.** JLS21 needs
  sub-exponential LPN over Z_p, but CIMR25 supplies binary LPN. BGV12 needs a
  large modulus, but Reg05 gives a polynomial one. Kil88 needs malicious OT,
  but the OT page and EGL are semi-honest. GPSW06 is selective, and BM84 needs
  Z_p\*. A new rule, R13, reads these from
  `Resources/derivation-curation.json`, where every entry cites the wiki's
  own Statement. A requirement on a hypothesis is met by a given start (the
  claim then reads "assuming …"), or by a listed producer; otherwise the step
  is refused and named. A weakened conclusion is kept apart from the node's
  full fact. BW07 and both Wee22 edges are quarantined, since their
  hypotheses do not match their Statements.
- **R14**: circular evasive LWE, SIDH and SSDDH are refuted (AMYY25, CD22).
  Implications from them are marked vacuous and never listed as sources. The
  honest-majority MPC variants are settings, not assumptions.
- **Equivalence directions are classed separately (R1).** ISIS ⇒ SIS is the
  conditional direction.
- **Conflicts are checked against any derivation**, standard-model and
  precondition-clean, not just the shown chain (R8). This applies to derived
  barriers too, and an unstated chain counts against a `free` barrier.
  Quantum, CRS and idealised chains are context, never conflicts.
- **Derived barriers (R12)** now propagate only consequences that rule
  something out. Side edges with preconditions are excluded, barriers apply
  to start sets, circumventions are inherited only when they reach the pair,
  and redundancy covers derived barriers too.
- **Answers say more and claim less.** Recorded barriers carry qualifiers
  (unclassified, fixed-construction, stub). An answer lists what is recorded
  on its exact pair. A completion the target gives back becomes "the question
  becomes A ⇒ Z". Implied-by pairs carry tags and are never "minimal". The
  host hint never names the premise.
- **Tests**: `--selftest` runs 45 checks, one per finding: 38 on the
  manifest, 7 on patched copies. The golden file has 72 queries and 7
  mutation records the Swift test replays, plus sentinels that fail CI when
  the wiki moves under the curation. `--lint WIKI_ROOT` flags possible
  dropped conjuncts.

**What it cost on the data.** 1,084 default pairs became 1,022: 62 removed,
none added, and 45 now carry an assumption. BDH lost 26 and CDH 16, because
the record has no DLOG ⇒ OWF and BM84 needs Z_p\*. MPC lost the sources
whose OT is not stated to be malicious-secure. Derived barriers went from 451
records over 297 pairs to 406 over 272. Every true result lost is a record
gap; §2a lists the upstream asks that would recover them.

**Rejected.** GM's Z₂ encryption feeding BDOZ11 is likely wrong, but the
wiki's Statement does not state BDOZ11's field size, and the curation admits
only the wiki's text. It is an upstream ask and a residual risk (§10).

## 2026-10-10 — The explorer, derived sections and link previews, specified

[plans/relations-explorer.md](plans/relations-explorer.md) is the UI and
integration half of derivations. It is grounded in the app's code and run
against the reference engine and the real manifest. Nothing was compiled.

**The decisions it makes.**

- **The explorer** is a `Window` scene like Jobs, opened with ⇧⌘E;
  ⌥⇧⌘E is Explore From This Page. Both are free after enumerating every
  shortcut in `CCwikiApp.swift`, and `RootView.swift` declares none.
- **From is a SwiftUI token field** with `∧` between its tokens. Its
  suggestions replace the results palette-style, rather than floating over
  an AppKit `List`. It is matched by `FuzzyMatcher` over labels, aliases and
  ids.
- **Proofs are a disclosure outline**, expanded by default.
- **A one-reduction answer says "Recorded", not "derived"**, which is the
  one place it departs from derivations.md §7.
- **The inspector gets one collapsed pair of sections per page**, "Derived:
  implies" and "Derived: implied by", in the default models only and at
  depth ≥ 2. Rows are `⇒*`, secondary, with a step badge.
- **Link previews are a Swift-computed card per resolved `href`**, shown by
  `ccwiki.js` after 450 ms with no round trip. Math renders through a second,
  `html: false` markdown-it instance. Previews skip external links, the
  relation-meta paragraph, the reference byline and `TODO` placeholders. A
  barrier's card is titled by the page and says when it is circumvented.
- **The work lands as a Phase 0 PR of seams**, after which four tracks own
  disjoint files: engine, explorer, inspector and previews.

**Learned on the data.**

- DDH gets 27 derived rows and GapSVP 32. PKE has 18 derived sources.
- 236 of the 430 reference pages have no abstract to preview.
- The busiest page (LWE) links 55 distinct targets, about 70 KB of preview
  payload at worst.
- The site's Quartz popover renders the whole target page; CCwiki
  deliberately renders a summary card.

## 2026-10-10 — The derivation engine, specified and proved on the data

The maintainer decided that CCwiki will show derived relations: proof trees
labelled "derived by CCwiki from N recorded reductions", the default model
filter set to standard + quantum + CRS, and three features (a *Does A imply
B?* explorer, transitive groups in the inspector, link previews). Before any
Swift, the engine is specified in
[plans/derivations.md](plans/derivations.md) as twelve rules, R1–R12, and
implemented in Python as `scripts/derivations_reference.py`. The script was
run on the real manifest (wiki `ab81f02`) and wrote
`Tests/CCwikiTests/Fixtures/derivations-golden.json`: 40 query records plus
invariants, for the Swift corpus test to assert. Nothing was compiled; this
machine is Linux. `Package.swift` now excludes `Fixtures/` from the test
target.

**What the data decided.**

- **No free or unstated step after an idealised-model step (R5).** Steps
  after one must relativize. This blocks ROM ⇒ OIHF ⇒ OT ⇒ MPC at BH26's
  non-black-box step, which matches the wiki's own prose. With idealised
  models on, ROM derives exactly {OIHF, Merkle puzzles}. Allowing unstated
  steps with a caveat would add 45 facts from 9 starts, some of them true
  (GGM ⇒ OT, FAC ⇒ PKE against generic ring adversaries). The refusal loses
  them rather than risk a false one, and the answer names the step that
  blocked them.
- **The "standard model" filter is two phases, not a filter on edges.** The
  toggle only adds model-scoped facts. It never changes how a default fact
  is justified.
- **The minimal-depth chain is not always the strongest.** In 55 derived
  pairs, a longer fully black-box chain exists (DDH ⇒ iPRF: 2 unstated steps
  or 3 fully black-box ones), so an answer reports both.
- **Derived barriers have to be stricter than proposed.** The side edges must
  be standard-model only, not just in the default models: a quantum or CRS
  side reduction escapes the barrier it composes with. The rule gives 451
  records over 297 primitive pairs from 9 barriers, and none is contradicted
  by a recorded reduction.
- **Complexity classes are out entirely (R2).** All 45 inclusions have a
  class endpoint, five of them assumption-in-class facts such as Shor's
  `dlog ⊆ bqp`. Four more mixed edges (`{owf, ip} ⇒ czk`, …) conclude
  statements about classes.

**Surprises.** OT's closure is four objects, and nothing conjunctive reaches
OT, so *everything implying OT* has 22 single sources and no pairs. The R9
hint "a section of the target is derived" applies to 229 (start, section)
pairs, mostly because `owf` is a section of the hash function page.

## 2026-10-10 — The final-form wiki, LaTeX copying, and right-aligned comments

0.1.2 shipped (tag v0.1.2 on 610de81) and the wiki merged its final-form
reductions (ab81f02, 2026-10-04: 867 files, 283 reductions, 32 barriers,
430 references). The maintainer reported two things: LaTeX copying "wasn't
there", and pseudocode comments were not right-aligned.

**Investigated before building**, six readers in parallel and a critic over
their findings, all read-only. Learned:

- Copy TeX worked, but only as a right-click on prose math. The site's
  visible copy affordances are elsewhere: hover buttons under every
  algorithm and a preamble/JSON area on the macros page, both deliberately
  not ported in August. ⌘C copied glyph soup. The site's own KaTeX copy-tex
  is a no-op on prose math (Quartz renders `output: "html"`, no MathML), so
  ⌘C on the site only gives TeX inside algorithms.
- The comment alignment is one CSS rule in the site's Quartz plugin
  (`.ps-comment { float: right }`), not part of pseudocode.js.
- The new manifest still decodes (version 1, additive fields), but it broke
  what the app assumed: every variant now has a real heading title, so
  labels lost their host (21 edges touch `owf`, a variant); a lone `$` was
  stripped (IND$-CPA → IND-CPA, a false barrier statement); the contract's
  `heuristic` and `circumventedBy` were ignored; 35 new markdown-style links
  did nothing; and reduction pages showed no class, model or loss, because
  the site now injects that line at build time. CI's corpus step went red on
  one floor (more than 300 reductions; there are 283), with every search
  number holding.

**Built in three isolated tracks**, each reviewed for compile-correctness and
behaviour by separate reviewers before merging; the reviews caught the copy
row undoing the game-group width fix, raw TeX in rationale tooltips, and a
dead class link on older clones. Web: the copy handler, context menu,
hover copy row, macros copy area, right-aligned comments and the game-group
fix. Relations: the new fields, "Host § Title" labels, paired-`$` text, a
summary of the page's own record. Rendering: `RelationMeta`, a port of the
site's relation-meta line spliced under the H1, and markdown links resolved
like wikilinks and counted as backlinks.

**Not verifiable here** (no Swift toolchain, no WebKit): AppKit still calling
`willOpenMenu`, WebKit firing the DOM `copy` event with `clipboardData`, and
the float and flow-root layout in WebKit (measured in Chromium).

## 2026-09-27 — Search v2: ⌘S for concepts, ⇧⌘R for papers, ⇧⌘F for text

On `claude/search-v2`, cut from the QoL branch. The maintainer's decisions
and the design are in [plans/search-v2.md](plans/search-v2.md) §6.

**First a harness, then the change.** `SearchRelevanceTests` generates its
judgments from the wiki (every concept page by its title and each alias it
alone owns; every manifest variant by its heading) and CI clones the wiki
to run it on every push, printing success@1, success@5, MRR and each miss.
The old ⌘S put a concept page first for its own name 53.9% of the time.

**`ConceptRanker` puts it first 100% of the time**, and a query naming a
section opens the page at it. Tiered rules, not a blended score: how much
of a name matched, a concept's name before a reduction's, then the
maintainer's section priority, then BM25. References are out of ⌘S; they
get ⇧⌘R next. The rules were tried against the real wiki in a Python
replica of the index first (this container has no Swift), which reproduced
the old numbers exactly, so the Swift went in with its measurements known.

**Learned:** the misses were never BM25 being subtly wrong; they were a
reduction or a paper whose text repeats a concept's acronym. Section
headings repeat as page templates ("Participates in" on 117 pages), so a
heading only counts as a name when it is on fewer than three pages. The
README's shortcut table said "⌘S (or ⌘S)"; fixed.

**⇧⌘R, the references**, the same way: prototype and judgments first
(every paper by key, by title, by first author and year), then
`ReferenceRanker`: key → authors → title → all three → cited by a concept
page → abstract, with a year as a filter. ⌘S and ⇧⌘R now share one
`SearchPalette` view. Learned: concept pages cite their papers *through*
reductions since the migration, so cited-by needed a second hop.

**⇧⌘F, literal text**: `TextGrep`, in memory rather than FTS5 because
grep's job is the exact string, TeX included. Smart case, page order,
three lines per page. The old hidden ⇧⌘F alias for ⌘S is gone.

**Then "Did you mean", because the numbers asked.** A generated one-typo
set returned nothing 99.4% of the time. Correcting unknown words to the
nearest word of any name (Meilisearch's budgets: one edit from five
letters, two from nine) finds the page first 87.6% of the time.

**Joined and split words**, at the maintainer's request (`ArthurMerlin`,
`multiparty`): names are also compared with their word breaks removed,
and from the start of each word, instead of trying spaces inside the query.
Linear, so no length cap. Hyphens-removed and first-two-words-joined sets
went from about 2% to 100%; typos from 87.6% to 92.7%.

## 2026-09-27 — Welcome, What's New, and a round of quality of life

No release today, by choice: everything below accumulates in `CHANGELOG.md`
under 0.1.2 and ships together.

**`CHANGELOG.md` is now the one place release notes are written.** It is
written for readers, bundled into the app, and read three ways: the What's
New page after an update (only the releases since the version last run),
the full history from the Help menu, and each GitHub release's notes, cut
per version by `make release-notes` instead of GitHub's auto-generated list
of PR titles. `make package` refuses a version with no section, and a test
keeps the file well formed and newest first.

**The Welcome page opens before the library loads**, so a first-time reader
has something to read while the wiki downloads; its wikilinks resolve when
the wiki lands. Both pages are a new reader location, `.document`, rendered
through a synthetic `WikiPage` so they get the reader's typography, math and
link resolution for free. The Help menu's default item opened a help book
that does not exist; it now holds Welcome, What's New, Report an Issue.

**Then the small things**, each through CI: ⌘P prints on white or saves a
PDF (`@media print` last in `app.css`, so it outranks the dark tokens; the
print view needs an explicit frame or every page is blank); Back and Forward
restore the scroll position, kept in the page's own JavaScript for as long
as the document lives; opening a ⌘S hit runs the system find for the query
once the page reports it rendered; the inspector remembers itself, with
⌥⌘1–3; Random Page and Copy Wikilink; "N pages changed" after a pull; a
VoiceOver action on folder rows.

**Two parsing fixes toward parity with the site:** headings as markdown-it
reads them (indent, tabs, closing `#`s), and plain `aliases` split on commas
as Quartz's `coerceToArray` does. The audit also listed `key: [[x]]` parsing
as a flow list; that is what YAML says, so it stays.

**Bigger work now has a home**: its own branch, cut from this one. The
candidates are in [plans/roadmap.md](plans/roadmap.md), led by a search
proposal, [plans/search-v2.md](plans/search-v2.md), which lays out options
rather than choosing, because the choice is the maintainer's.

## 2026-09-27 — The first update arrived by the updater; what went into the next one

**v0.1.1 installed itself.** The maintainer downloaded v0.1.0, ran Check for
Updates…, and the app downloaded 0.1.1, verified its signature, replaced
itself and relaunched. The one hitch was not the updater's: the copy they
first opened was an old `make install` build, which also called itself
0.1.0 because the `VERSION` file said so, and had no updater in it at all.

**So local builds now say they are local.** Anything not built from an exact
`vX.Y.Z` tag is stamped with the latest tag plus `-dev`, and About shows the
build number under the version. A `-dev` build never checks on its own and
is never replaced. The rule: *a build that is not a release must not be able
to look like one.*

**Then the reader and the jobs window**, in three batches, each through CI:

- **⌘O remembers.** With nothing typed, the twelve most recent pages come
  first under a Recent heading, the one on screen left out, so ⌘O then
  Return goes back. First draft keyed the rows by index to place the
  headings — the exact stale-rows bug in `PROBLEMS.md` — and was rewritten
  to key by page and place the headings by id before it was pushed.
- **Copy TeX** on a right-clicked formula, and Open Page on cryptology.city
  and Copy Link to Page on every page's menu. See
  [plans/render-pipeline.md](plans/render-pipeline.md) §3 for why the
  formula under the pointer is known in time.
- **Settings opens on Reading**; Tools became Ingestion and says reading
  needs none of it. Install and Relaunch no longer asks twice.
- **The transcript left the main actor**: file writes on a serial queue,
  view updates batched to one per 100 ms and never later than that. Large
  wiki assets are read off the main thread, with WebKit's `stop` honoured;
  barrier pages stopped sweeping every barrier for every reduction.

None of the UI has been looked at yet; the release is the visual gate now.

## 2026-09-27 — v0.1.0 shipped; ⌘S searches the wiki

**v0.1.0 is the first release**, published by `release.yml` from the merged
branch with the zip, its checksum and its Ed25519 signature. The repository
was made public the same day, which the updater needs: it has no GitHub
credentials, and GitHub hides a private repository's releases and downloads
from unauthenticated requests. It also made the Actions minutes free.

**⌘S now opens Search All Pages**, the first change meant to arrive by the
updater. ⌘S is Save by convention, but CCwiki has no documents, so the File
menu's Save slot is emptied (`CommandGroup(replacing: .saveItem) {}`) and
nothing else can claim the chord. ⇧⌘F keeps working through a zero-size,
zero-opacity button in `RootView`, since SwiftUI gives a menu item one
shortcut and `.hidden()` would disable the alias's shortcut too.

## 2026-09-27 — A review pass over the branch, and what it caught

With about three thousand lines on the branch that had only ever been
compiled and unit-tested, a review of the whole diff against `main` was the
next gate. It found ten things; all are fixed and CI is green. The three
that would have bitten a real user:

- **A merged PR could be mistaken for the job's own.** `gh pr view <branch>`
  resolves a merged PR for a reused branch name, so a job that aborted would
  have been marked "opened" with a stale URL and had its worktree pruned.
  Confirmation now asks for *open* PRs on the branch created after the job
  started, with a test for the filter.
- **Reset Clone under a running job.** A worktree's metadata lives in the
  clone's `.git`; deleting the clone breaks every git step the job has left.
  Refused, and the button disabled, while a job is active.
- **The relaunch could strand the user.** It launched the new instance and
  then quit unconditionally: a launch failure left no app (with the old one
  already in the Trash), and answering "Don't Quit" to the running-jobs
  question left two instances on one clone and one search index. The jobs
  question now comes first, and the quit only after the launch succeeded.

The one worth a rule: **an in-place bundle swap changes what the running
app reads from disk.** A WebContent restart after an update would have
loaded the new release's `ccwiki.js` against the old Swift. The render
pipeline is now served from a per-build copy in Caches made at launch, so
the pair stays matched until the relaunch. (`prompts/ingest.md` is still
read from the bundle at job start; a job started after an update composes
the new prompt. Noted, not fixed.)

The rest: a false success when an install was already in flight; a manual
check erasing the "installed, relaunch" note; a pid-registry race for
short-lived children; `dist` and `package` unsafe under `make -j`; and the
same download and request code in four places, now one `GitHubHTTP`.

## 2026-09-27 — Reading needs nothing installed

The audit's first finding, closed for real: a Mac without Apple's Command
Line Tools has no working `git`, and the reader used to fail at the first
sync with a git-flavoured error. `SnapshotService` now fetches the wiki
without git: one request to GitHub's branch API for the head commit, the
tarball of *that* commit from codeload (so the marker and the content cannot
disagree), unpacked with the `tar` in every Mac's base system, moved into
place atomically, with a `.ccwiki-snapshot` marker naming the commit. The
layout is a clone's, so `WikiIndex`, `MacroTable` and `RelationsManifest`
read it unchanged, and the status bar dates the wiki from the marker.

**The decision that kept it small:** the snapshot reports the same
`SyncOutcome` cases as `GitService.sync`, so `AppModel.sync` only chooses
which service to call. When git turns up later, the ordinary clone path
replaces the snapshot — it lands beside it and is moved in only on success,
so a failed clone never costs a working copy. The one dead end is a clone
with no git left to update it, which says so and points at Reset Clone.

**What changed for the reader:** the Command Line Tools state is gone from
the empty view; Settings > Tools still offers the installer, for jobs. The
`requiredForReading` notion left `ToolLocator` with it.

**Also in this batch:** PDF as an alternate document type and `ccwiki://` as
a URL scheme, both through `onOpenURL`; ⌘-click opens the page on the site
(the app has one reader window, so that is what "open elsewhere" means);
the broken-link banner behind a Reading preference, off by default; and
three long-tail fixes from the audit (§1.10, §1.12, §2.5).

**Not verified here:** the snapshot's download and unpack need a network and
a Mac. The marker, the branch-API parsing, the unpacked-root rule and the
outage classification have tests.

## 2026-09-27 — The app updates itself, and no Developer ID is involved

**The question that changed the plan.** The distribution plan said a
Developer ID was the price of admission. Asked whether it really was, the
honest answer turned out to be: only for a frictionless *first*
double-click. Gatekeeper assesses only files carrying the quarantine
attribute, which browsers add and an app's own `URLSession` download does
not (CCwiki does not opt in to `LSFileQuarantineEnabled`). A bundle the app
fetches and unpacks itself is ad-hoc signed and unquarantined, and launches
exactly like the one `make install` put there. So the first install costs
one trip to Privacy & Security, and every update after it costs nothing.
The maintainer chose that trade.

**What stands in for Apple's signature** is an Ed25519 signature over the
release zip, made with a key only the maintainer holds and checked against
the public half built into the app (`ReleaseKey.swift`). CryptoKit does it
with no dependency. TLS to github.com protects the transport; the signature
protects against a compromised GitHub account, which a `.sha256` beside the
zip never did. `make release-keys` makes the pair once and embeds the public
key; it refuses to run twice, because replacing the key orphans every
installed copy.

**The installer's order is the safety argument.** Download both files to a
temporary directory; verify before unpacking; unpack with `ditto`; check the
bundle identifier, the version the release promised, and `codesign
--verify --deep --strict`; only then move the running bundle aside, the new
one in, and the old one to the Trash, undoing the first move if the second
fails. Relaunch is a separate, user-initiated step
(`NSWorkspace.OpenConfiguration.createsNewApplicationInstance`, then
terminate). It never installs while a job is running.

**Two release paths share one artifact.** `make package` (ad-hoc, universal,
Ed25519-signed) and `make dist` (Developer ID, notarized, and now also
Ed25519-signed) both produce `CCwiki-<v>-macos.zip` plus `.sha256` and
`.sig`; `make github-release` uploads all three, and refuses without the
`.sig`, since the app installs nothing without it. `release.yml` runs the
package path on a tag push with the key as a repository secret.

**Not verified here:** the download, unpack and swap need a real release
and a real Mac. The signature check, the `.sig` format, bundle inspection
and asset selection have unit tests. The first real release is the test of
the rest, and the plan says to do it from the laptop once before trusting
the workflow.

**What surprised me.** `ReleaseInfo` needed to become partly mutable
(`var archiveURL: URL? = nil`) to keep its memberwise initializer usable
with and without assets; a `let` with a default is excluded from it.

## 2026-09-26 — Block A and most of Block B, verified by a new CI workflow

The audit's fixes, in five batches on `claude/amazing-curie-swfkbd`. The
table in [plans/audit-2026-09.md](plans/audit-2026-09.md) §6 says which item
each batch closed; what follows is what was learned doing it.

**The review machine had no Swift toolchain, so CI became the compiler.**
`.github/workflows/ci.yml` runs `make check` on a `macos-15` runner in about
half a minute, and every batch was pushed, read back from the runner's log,
and fixed before the next. Three things it caught that reading did not:

- swift-testing's `#expect` evaluates a call inside a closure over an
  *immutable* copy, so `#expect(history.visit(x))` on a mutating method does
  not compile. Hoist the call into a `let` first.
- `NSLock.lock()` is unavailable from an async context. `withLock` is the
  form Swift 6 accepts there.
- An off-by-one in a bounded-history test: the first visit records nothing.
- `swift build --arch arm64 --arch x86_64` fails with "duplicate output
  file" on the runner's toolchain. One build per architecture and
  `lipo -create` is what `build.sh` does now, and CI assembles the universal
  `.app` and uploads it as a one-day artifact — on pull requests, `main` and
  manual runs only, since this is a private repository and macOS minutes
  count ten-fold against the Actions quota.

**The visual gate has not run.** Every UI change here — the sync log sheet,
the Command Line Tools state, the blockers list in the ingest sheet, the
Updates section, the trimmed context menu — compiles and is reasoned about,
and none has been looked at. `make shots` on a Mac is the next step before
trusting any of them.

**Decisions worth recording.**

- **Macros travel with every render** rather than being re-injected as a user
  script. The JS compares a canonical key of the table and rebuilds
  markdown-it only when it differs, so the cost in the common case is a sort
  of 122 keys. This removed the "must be known before the web view is built"
  constraint entirely.
- **The git stub is detected with `xcode-select -p`, never with `git
  --version`.** On a Mac without the Command Line Tools the latter pops the
  system installer, and a check that runs at every launch would pop it at
  every launch.
- **Tool discovery is two phases.** `git` is one `stat` and is all the reader
  needs, so the launch task awaits it and goes on; the ingestion tools, which
  may each cost a login shell, are found afterwards. A generation counter
  keeps a re-discovery started from Settings from being overwritten by a
  slower one that started earlier.
- **`NavigationHistory` is its own type** so the rule that was wrong — asking
  for the current page without an anchor is not a visit — has a test that
  needs no web view. The sidebar observer was left as it was; the model
  simply no longer treats its re-selection as a move.
- **The update check is tier 1 and nothing more.** One request, a numeric
  comparison, a link. It is inert until a release exists, and a `0.0.0`
  build never asks. The decision not to build Sparkle is in
  [plans/distribution.md](plans/distribution.md) §3 with its cost.
- **Job records are written on every state change**, not at the end, so a
  crash mid-run comes back as "Interrupted" rather than vanishing. The
  transcript file is pointed at, not re-parsed; that half is still open.
- **Indented code blocks are still not inert for the wikilink parser**,
  deliberately: a nested list item is indented four spaces too, and hiding
  its links would be worse than the bug.

**What surprised me.**

- `AppKit`'s default `WKWebView` context menu carries Back, Forward and
  Reload, and Reload blanked the reader for good. Overriding
  `willOpenMenu(_:with:)` on a subclass and dropping the items by their
  `WKMenuItemIdentifier…` identifiers is the whole fix; the crash-recovery
  path (`webViewWebContentProcessDidTerminate` plus an `onReady` re-render)
  makes a stray Reload survivable anyway.
- Quartz strips `%% comments %%` over the whole source before anything else
  reads it, fences included. The per-line masking here was subtly different
  in two ways; the fix was to use its regex on the whole text and delete the
  per-line logic rather than reconcile them.

## 2026-09-26 — Audit for a public download; the distribution plan

No app code changed. Two plans and one Makefile fix.

**The question was "what would we work on next to turn this into something
people download".** Answered by reading every source file against that
scenario rather than against the developer who has been using it. The result
is [plans/audit-2026-09.md](plans/audit-2026-09.md): eight things that break
a stranger's first launch, a correctness tail, reader usability gaps, the
performance items that scale with the corpus, and an ordered list of PR-sized
work. [plans/distribution.md](plans/distribution.md) covers signing,
notarization, a release workflow, and three tiers of update mechanism.

**The three findings that matter most**, because they hit the exact path a
non-developer takes (launch → auto-clone → read):

- **Reading requires git, and a fresh Mac's `/usr/bin/git` is Apple's
  install-the-developer-tools stub.** It passes `isExecutableFile`, so the
  app raises no warning and the clone fails with "exit 1, see the sync log",
  and the sync log is shown nowhere. The short fix is to detect the stub and
  offer `xcode-select --install`; the real one is to fetch a tarball of
  `main` with `/usr/bin/tar`, which is base-OS, so the reader needs no
  developer tools at all.
- **First launch renders every page with broken macros and never says so.**
  `macros.ts` is read before the clone exists and baked into a
  `documentStart` script that is never rebuilt. After the clone, the model
  has 122 macros and drops its warning; the web view still has none.
- **The Makefile's release identity was the template author's.** `make dist`
  would have failed at `sign` on its first run. Fixed on this branch:
  `CERT_NAME` derives from `DEVELOPER_NAME` and the notary profile is
  `ccwiki-notary`. The entitlements also carry two hardened-runtime
  exceptions justified by "we spawn git and claude", which is not what those
  entitlements govern; the plan says to drop them and verify on a notarized
  build.

**On updates.** The worry was a complicated pipeline. The recommendation is
the opposite: a daily call to the GitHub releases API with an "update
available" line in About, and a Homebrew cask so `brew upgrade` does the
rest. Sparkle is written up with its real cost here (a framework in a
hand-assembled bundle, inside-out signing, an appcast) and deferred until
there is evidence people stay on old versions.

**What surprised me.**

- Following any `[[page#heading]]` link across pages corrupts back/forward:
  the sidebar's selection observer re-opens the page without the anchor,
  which counts as a new location, so the anchored entry is pushed twice and
  Forward is wiped. Thirteen corpus links and every Relations-pane variant
  take that path. No history test exists.
- Launch does up to nine seconds of main-thread busy-waiting on a Mac
  without `gh`, `claude` and `node`, which is every non-developer's Mac,
  plus a blocking `gh auth status` network call before the first frame.
- `"unable to access"` in the offline detector matches every HTTP error git
  reports, so a 403 or a certificate problem shows the calm wifi-slash.
- The review machine had no Swift toolchain, so every line reference was
  read, not run. `make check` and `make shots` on a Mac are the next step
  before any of the fixes land.

## 2026-08-24 — The wiki's relationships become data, and the ingestion prompt stops undoing them

The wiki migrated its relationship claims out of prose and into first-class
reduction and barrier pages, plus a generated manifest at
`.reductions/relations.json`. CCwiki now consumes it. Depth in
[plans/relations.md](plans/relations.md).

**The most urgent thing was not the manifest.** Surveying for existing
relationship derivation turned up almost none — `WikiIndex.backlinkMap()` and
nothing else; no prose scraping, no hardcoded lists — but it did turn up
`prompts/ingest.md` Step 4, which *instructed the agent to append prose
relationship bullets to `# Other results`*. That is precisely the form the
migration removed, and upstream had already deleted the same instruction from
their own prompt, saying: "Left alone, every accepted submission would have
undone that migration a bullet at a time." Every ingestion job CCwiki launched
would now open a PR that fails `npm run lint`. Fixed first, before any manifest
work, by deferring to `.github/prompts/paper-submission.md` instead of
restating it — which is what the file's own design rule said to do all along,
and the rule it had quietly broken.

Two false claims went with it: the prompt asserted that CCwiki "enforces on the
diff" mechanical limits that `DiffGuard` would enforce, and `DiffGuard` has
never been built. `plans/ingestion.md` §4 still specified it in terms of bullet
formatting, so that spec was rewritten too.

**Reading the manifest from the clone, not over HTTP.** The wiki serves it at a
static URL, but `GitService.sync` already does a full clone, so the file is on
disk at the *same commit as the pages it describes*. That makes version skew
impossible rather than merely unlikely, keeps reading offline, and means there
is no refetch policy to get wrong. Same contract `MacroTable` has with
`macros.ts`.

**One row is one hyperedge.** 42 of the 343 reductions have more than one
hypothesis, and `hypotheses` is a conjunction. The guard is structural rather
than careful: no query in `RelationsManifest` returns a `(from, to)` pair, so
nothing downstream can flatten what it never receives. A corpus test asserts row
counts track edges rather than endpoint pairs.

**The class order is the part that is silently wrong if you get it backwards.**
`implies` points narrower → broader, and a barrier against class B bites a
reduction of class C iff `C implies* B`. The regression test uses a live pair —
`red-oihf-to-ot-bh26` is `free`, `bar-oihf-to-ot-bh26` is `fully-black-box`,
same hyperedge — where the correct answer is *no conflict*. Inverted, that pair
reports a contradiction. Worth knowing: **five hyperedges are shared by a
reduction and a barrier and zero conflicts fire today**, so the conflict
indicator is implemented and tested but appears nowhere. That is the honest
state.

**`make shots` earned its keep again.** The first Relations pane was
model-correct and unreadable: every row led with the object named in the section
header above it, spending two of three lines restating context and truncating
the conclusion. Rows now lead with the end of the edge you are *not* on, with
any other hypothesis named underneath as "also needs …" — the conjunction in
words. A second pass fixed section headers that folded the object name in
front of the role, so "Bounded-Error Probabilistic Polynomial-Time is contained
in" truncated to leave "contained in" and "contains" indistinguishable. Neither
bug was visible to a unit test.

**Surprises worth recording.**

- **Every one of the 131 variants has `title` equal to its own `id`.** So the
  manifest cannot name them, and the label has to come from the host page's
  heading text — which works because `WikiPage.headings()` already computes
  Quartz-identical ids.
- **The migration rewrote the host pages' prose**, pointing `# Other results`
  bullets at reduction pages rather than at endpoint pages. Page URLs did not
  change, but the backlink graph changed shape underneath: corpus links went
  from 673 to 3,277, and a primitive's Backlinks pane is now largely reduction
  slugs. That is the pane getting *worse* exactly where Relations makes it
  better — which is the argument for the new tab, not against backlinks.
- **The wiki now generates a `## Participates in` block into the markdown
  itself.** The reader renders it for free, which is why Relations is an
  inspector tab rather than an inline section: the tab carries what the
  generated block does not — kind, class, model, status, source.
- One dangling reference upstream (`bar-oihf-to-ot-bh26` names a reduction
  *slug* where an id belongs) and four propositions with empty titles. Both
  degrade rather than throw.
- `https://cryptology.city/docs/relations-json` — the manifest's own `schema`
  URL — **404s**. Only the GitHub source resolves.

**The clone gained 380 pages**, so browse had to absorb them: `Reductions/`
collapses to one row beside References (a reduction is not somewhere you browse
*to*), `Barriers/` stays an ordinary folder at 37, and `PageKind` learned both
directories — it had a dead `.reduction` case with no directory and a
`.separation` case the wiki never used.

101 tests, all green against the real corpus.

---

## 2026-08-22 — Folder listings grow up; the ingestion path stops fighting itself

**Folder pages** now carry sticky alphabetical dividers and a **Hide stubs**
checkbox, mirrored in Settings and applied to the sidebar as well. The numbers
argue for it: 19 of 38 Primitives are stubs, against 4 of 200 References — so
"hide stubs" is the difference between a page of things to read and a page of
things to write, and it is a toggle rather than a default because both are
legitimate. The listing says how many it is hiding.

**The ingestion path's space problem is fixed at the cause.** A second real job
threw three confusing symptoms — `sync-cryptobib` failing, `npm ci` "not
installed", and a denied `ln` — and every one traced to the same thing: the
worktree lived under `~/Library/Application Support`, whose space arrives as
`%20` in the wiki's own `scripts/*.mjs`, which read `import.meta.url.pathname`
without decoding it. The agent worked around it with a symlink into `/tmp`,
which then needed `ln`, which is not in the allow-list.

**The earlier fix — a warning in the prompt — was wrong, and I said so in
PROBLEMS.md.** A warning does not fix a broken path; it moves the cost onto the
agent, and it cost two jobs. Worktrees now live in
`~/Library/Caches/CCwiki/worktrees`: no space, and exactly the right semantics
for something created per job and pruned on success. Everything durable stays in
Application Support. `GitService.repairWorktrees` runs `git worktree repair` on
load, because a worktree records its own absolute path.

Verified directly: `readdirSync` on an un-decoded `import.meta.url.pathname` —
the precise call that failed — now succeeds in the new location.

**Two guardrails were also mis-modelled.** Claude Code refuses output redirection
outside the working directory and refuses compound commands where any part is
unapproved, both regardless of `--allowedTools`. That is why an allow-listed
`npm ci` never ran: it was `npm ci > /tmp/log 2>&1`. The prompt now says both
plainly, and points at the `Read` tool for PDFs instead of `pdftotext`.

## 2026-08-22 — Renamed to CCwiki; the sidebar stops treating references as peers

**Renamed** from the CityDesk working title. Target, bundle id, type names, the
`ccwiki://` scheme, the `CCWIKI_*` environment variables, and the Application
Support directory — which would have orphaned a 35 MB clone and the transcripts
of jobs that already ran, so `AppPaths` moves the old directory to the new name
on first launch.

**The icon** is now the wiki's own logo reduced to what survives being an app
icon: the purple, the concentric rings, the skyline, and CC in the middle. Two
words of wordmark are unreadable at 32 pt, so it collapses to the initials and
everything else steps back. The skyline keeps two towers and two spires, because
an even row of blocks reads as a barcode; below 32 pt it is dropped entirely.

**References left the sidebar tree.** 200 of 293 pages — 68% — are references,
so the tree was two-thirds citation store, and following a citation expanded
`References/` and scrolled the concept structure off screen. The tree is now the
93 concept pages (all five folders visible at once), references are one row that
opens the folder page in the reading pane, and a **"Cited by"** section appears
above the tree while you read a reference. Reasoning and the rejected
alternatives are in [plans/design-system.md](plans/design-system.md) §3a.

The measurement that settled it: the sidebar was least useful exactly when you
most needed it, because arriving at a reference is *always* by link, and the one
question you have on arriving is what brought you here.

## 2026-08-22 — M3: polish

The parts that only matter when something goes wrong. 68 unit tests.

**Backlinks and status badges** shipped in M1, so M3 was error states, an icon,
and the Settings window the pre-flight messages had been telling people to open
without one existing.

**Every failure now has a designed resting state**, documented in
[plans/design-system.md](plans/design-system.md) §4b. The one worth calling out:
**being offline is not a fault.** The reader works entirely from the clone, so
it gets a `wifi.slash` in tertiary grey and "reading from the last pull", not a
warning triangle. `GitService` tells an outage from a real problem by matching
git's own vocabulary — "could not resolve host", "failed to connect" — because
git reports every one of them as exit 128.

**A worktree left behind by a crash** is now found at launch, not just after the
next job finishes. Verified by making one by hand and relaunching: the app found
it, warned, and offered to prune.

**Settings** (⌘,) is deliberately small: tool paths with **Locate…**, GitHub
auth and push-credential state, the storage locations, and the vendor manifest.
Every row says what CCwiki currently believes, so the window doubles as the
answer to "why isn't this working".

**The icon** is a lowercase λ on the website's purple, standing among three
blocks. λ is the wiki's own `\secpar` — precise to this audience, unlike
anything else in a Dock, and still legible at 16 pt where the blocks are dropped
as grit.

**What surprised us.**

- **`showSettingsWindow:` does nothing for a SwiftUI `Settings` scene.** It is
  the macOS 13 selector and it silently no-ops, so the harness kept capturing
  the reader. `SWIFTUI-RULES.md` §6.4 already said the macOS 14 idiom is
  `@Environment(\.openSettings)` — which only a *view* can call, so the model
  asks with a counter and `RootView` performs it, the same shape as the jobs
  window.
- **`NSApp.keyWindow` is not the frontmost window.** A freshly opened Settings
  scene is in front without being key, so the capture fell through to the
  reader. `NSApp.orderedWindows` is front-to-back and is the right question.
- **macOS revoked the Screen Recording grant partway through.** It re-prompts
  periodically. The harness already falls back to its own capture, which renders
  everything except `NSVisualEffectView` backdrops — enough to verify a Form,
  not enough to verify a sidebar.

## 2026-08-22 — M2: ingestion

Drop a PDF on the reader, or paste an ePrint/arXiv/DOI/ECCC link (⇧⌘N), and
CCwiki runs `claude` in a throwaway git worktree, streams the transcript into
a jobs window (⇧⌘J), and ends at a **draft** PR. 61 unit tests.

**The design decision everything follows from.** The wiki already has an
ingestion contract — `.github/prompts/paper-submission.md`, 238 lines, with five
merged `[paper]` commits behind it. So `prompts/ingest.md` is an *envelope*: it
states the job, points the agent at that contract **read from the live
worktree**, and adds only what the server-side pipeline cannot run — `npm ci`,
the full lint, `npx quartz build`, `npm run sync-cryptobib`, and the diff
ceiling. `PromptComposer` fills placeholders and nothing else. If it ever grows
a paraphrase of the wiki's rules, delete it: the app would be teaching agents a
snapshot that goes stale the day the wiki's own prompt changes.

**Driving the CLI.** `--output-format stream-json` is what makes the jobs panel
a log rather than a wall of text: every event is a structured step, so the
transcript renders `Bash  npm run lint` with its result indented beneath, and
the terminal `result` event carries the turn count, the cost, and any
`permission_denials`. `--permission-mode acceptEdits` plus a **scoped**
allow-list, never `bypassPermissions` — edits inside a throwaway worktree are
safe to auto-accept, shell commands are not.

**Four terminal states, and they are not all failures.** `opened(url)` prunes
the worktree; `aborted(reason)` keeps it and is shown in orange with "that is a
good outcome", because the prompt asks the agent to decline rather than guess
and punishing that visually would teach the wrong lesson; `failed` and
`cancelled` keep the worktree and offer "Reveal in Terminal".

**The first real run, end to end.** ePrint 2026/1769 → **draft PR
[#36](https://github.com/axhoover/cryptology.city/pull/36)**: one new reference
page and two bullets on `content/Primitives/secret-sharing.md`, +31/−0. The
agent ran the full lint (294 pages, 0 errors), `npx quartz build` (clean) and
`sync-cryptobib`, then pushed and opened the PR as a draft. 59 turns, 11m 15s,
$5.46. The worktree pruned itself; the reader's clone stayed on `main`, clean.

**What surprised us.**

- **`gh auth login` does not imply `git push` works.** `gh auth status` was
  healthy and `git ls-remote` succeeded, but the account's `git_protocol` is
  `ssh`, so no HTTPS credential helper existed and the push would have failed at
  the very end of a twenty-minute job. CCwiki now configures one on its **own
  clone** (`--local`, never the user's global config) and pre-flight refuses to
  start a job that could not push. The rule: anything a job needs at the end
  gets checked at the beginning.
- **The turn budget has to match the workflow.** `--max-turns 60`, copied in
  spirit from the wiki's workflow (which uses 40), was badly wrong: the first
  real run spent 54 turns before writing a single file, because our prompt adds
  four local validation steps that workflow does not have. Raised to 200; the
  real bound on a runaway is the Cancel button and the live cost readout.
- **The allow-list matches on a command's first word.** Seven of the run's
  denials were `cd X && git …` or `ln` — all harmless, all refused, all
  costing turns. The child already starts in the worktree, so the fix was to
  say so in the prompt rather than to widen the list toward uselessness.
- **A dry-run mode paid for itself immediately.**
  `CCWIKI_INGEST_DRY_RUN=1` runs every mechanical step — worktree,
  submodules, pre-flight, composition — and stops before the agent, writing the
  composed prompt into the transcript. It caught the credential gap and the
  prompt substitution bugs for free.

## 2026-08-22 — M1: the reader

CCwiki reads the wiki offline. `make check` (47 tests) and `make shots` both
pass; screenshots are in `build/shots/`.

**Recon first.** Seven parallel agents read the wiki repo and the platform
before any code was written, and three findings changed the design:

1. **The LaTeX macros are not in `Glossary/latex-macros.md`.** That page is a
   documentation table of macro *names*. The definitions are in `macros.ts` at
   the repo root, as a TS `Record<string,string>`, and `quartz.config.ts` feeds
   that object to both `Plugin.Latex` and `Plugin.Pseudocode`. The brief said to
   inspect how the glossary page stores them; the answer is that it does not.
2. **The wiki ships a patched `pseudocode.js`** with an `\algname{...}`
   directive that upstream `pseudocode@2.4.1` does not have — and all 58
   pseudocode blocks in the corpus use it. Vendoring from npm would throw a
   parse error on every algorithm block in the wiki. `scripts/vendor-web.sh`
   pulls it from a pinned wiki commit and checks its sha256.
3. **The repo already has an ingestion prompt** —
   `.github/prompts/paper-submission.md`, 238 lines, with five merged `[paper]`
   commits behind it. So `prompts/ingest.md` here is an envelope that points the
   agent at the repo's own contract read from the live worktree, and adds only
   the local checks the server pipeline cannot run. No house style is compiled
   into the binary.

**Built.** The Quartz slug port (`path.ts` line by line, plus github-slugger),
the wikilink resolver, a YAML-subset frontmatter parser, the `macros.ts`
tokenizer, the page index with backlinks, the `ccwiki://` scheme handler and
web controller, the vendored render pipeline, SQLite FTS5 search, the fuzzy
quick-switcher, git sync, and the three-pane UI. Nine hundred lines of it are
ports; the value is in matching Quartz exactly rather than approximately.

**Gates.** `make check` = compile + 47 unit tests. `make test-corpus`
additionally resolves all 673 wikilinks in the real 293-page corpus: 660 pages,
1 asset, 6 folders, 3 same-page anchors, and exactly the 3 known dead links —
matching the recon's independent count. All 297 pages pass the frontmatter
schema check, and all 122 macros parse.

**What surprised us.**

- The quick switcher's model was correct and its *view* was stale.
  `ForEach(Array(results.enumerated()), id: \.element.id)` plus index-based
  selection meant the footer count updated on every keystroke while the rows
  kept showing the previous query. Unit tests could not have caught it; the
  screenshot gate did, on its first run. The rule is now: selection by id,
  never by index, and never enumerate into a `ForEach`.
- `screencapture` needs the Screen Recording permission, which an agent session
  does not have by default. The app grew a `ScreenshotRunner` that drives itself
  through a plan of views and hands off to `scripts/shots.sh` — which turns out
  to be a better gate than ad-hoc screenshots anyway, because it is repeatable.
- Two path bugs cost real time, both from trailing slashes and strict parsers:
  a URL built from a directory carries a trailing `/`, so the scheme handler's
  `hasPrefix(root + "/")` containment check was testing for a double slash and
  404ing every asset; and AMFI rejects `--` inside an XML comment in an
  entitlements file, surfacing as `syntax error near line 16` during codesign.

**Deliberate divergences from the website**, both documented in
`plans/wiki-model.md`: unresolved wikilinks render as visibly broken rather than
as links to nowhere, and the reference byline paragraph is hidden in the page
because the app's own reference bar carries it and stays visible while scrolling.
Everything else — including Quartz's quirks around repeated headings, `a#x#y`
anchors, and case-sensitive slug matching — is reproduced rather than fixed.

**Next: M2, ingestion.** Designed in `plans/ingestion.md`, not yet built.

## 2026-06-28 — Metabolized learnings from the first app on this template

Folded `LEARNINGS.md` (general lessons from building the first app — an
outdoor-weather feature — on this scaffold) into the permanent docs, then
deleted the copy. Where each landed:

- `SWIFTUI-RULES.md` **§5.6** — `foregroundStyle` resolves innermost-wins (a
  tinted container can host a differently-colored inline child; the corollary
  bites the "explicit `.foregroundStyle(.primary)`" habit).
- `SWIFTUI-RULES.md` **§11 Swift Charts** (new) — overlaid lines need distinct
  `series:` or they merge into one path; the x-domain is the union of all
  plotted data, so clip overlays to the primary series' window.
- `SWIFTUI-RULES.md` **§12 Concurrency** (new) — a `@MainActor` type adopting a
  delegate protocol needs an isolated conformance (`@MainActor CLLocationManagerDelegate`).
- `plans/build-system.md` — new "Permissions & capabilities" section: usage
  prompts work in this ad-hoc-signed, no-Xcode bundle given the right
  `NS…UsageDescription` keys; the sandbox decides whether a `com.apple.security.*`
  entitlement is also needed; always design the denied path.

Appended §11/§12 rather than renumbering so the existing §9/§10 cross-references
in `PLAN.md` / `PROGRESS.md` stay valid.

## 2026-06-28 — Template scaffold (the "CCwiki" baseline)

Built the template this repo ships as:

- **Build system** lifted from the Casette app's SwiftPM-only setup and
  generalized: `Package.swift` (one exe + one test target, Swift 6 mode, no
  deps), `build.sh` (swift build → `.app` → codesign, ad-hoc fallback),
  `Makefile` (build/check/test/run/install + sign→notarize→staple→zip `dist`
  pipeline), `Resources/Info.plist`, sandboxed `CCwiki.entitlements`,
  `scripts/make-icon.swift` (pure-CoreGraphics doc-and-table glyph).
- **App**: `NavigationSplitView` with a `SidebarSection` enum driving a lorem
  reading column (`ReadingView`, measure-capped) and a native sortable `Table`
  (`DataTableView`) with a reusable `StatusBadge` and a footer count. State in
  one `@Observable @MainActor AppModel`; type/metrics centralized in `Theme`.
- **`scripts/rename.sh`** — the meta feature: `cp -R` then one command renames
  target, `.app`, bundle id, dirs, and file contents.
- **Tests**: swift-testing suite covering model load + status sort ordering.
- **Docs**: this file, `PLAN.md` (index, written for the fresh-copy workflow),
  `PROBLEMS.md`, and `plans/{architecture,build-system,design-system,renaming}.md`.

Gates run: `make check` ✓, `make test` ✓ (3 tests), `make build` ✓ (icon +
signed `.app`), live launch ✓ — both destinations render correctly, app stays
alive across a sidebar switch (no constraint crash).

Design work was driven through the macos-design, typography-designer, and
swiftui-pro skills per `CLAUDE.md`, before and after writing the views.
