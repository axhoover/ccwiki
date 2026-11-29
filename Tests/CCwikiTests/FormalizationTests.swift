import Foundation
import Testing
@testable import CCwiki

/// prove2.me formalization links: the cases of the wiki's
/// `quartz/plugins/transformers/formalLinks.test.ts`, ported, plus how the
/// manifest and the status snapshot are read and what a render request
/// carries.
struct FormalizationTests {

    // MARK: Fixture

    static let theoremID = "a2116c31-7349-5f74-89c9-f88fabe7590a"
    static let milestoneID = "60f917de-51ec-5fd6-8915-5ed737628c52"
    static let definitionID = "4efe456f-28d7-5667-904a-5b7c9494f104"
    static let rom = "CryptologyCity.schnorr_rom_security"
    static let sim = "CryptologyCity.schnorr_sim_bound"
    static let def = "CryptologyCity_SchnorrROM"

    static func item(
        _ kind: String, _ lean: String, _ id: String, covers: String? = nil
    ) throws -> FormalItem {
        try #require(FormalItem(kind: kind, lean: lean, prove2me: id, covers: covers))
    }

    /// The site test's snapshot: the goal Proved, the milestone Open, and a
    /// definition, which has no status.
    static func snapshot(milestone: String = "Open", goal: String = "Proved") -> FormalStatusSnapshot {
        FormalStatusSnapshot.decode(Data("""
            { "version": 1, "items": {
              "\(theoremID)": { "kind": "theorem", "lean": "\(rom)", "status": "\(goal)" },
              "\(milestoneID)": { "kind": "theorem", "lean": "\(sim)", "status": "\(milestone)" },
              "\(definitionID)": { "kind": "definition", "lean": "\(def)" }
            } }
            """.utf8))
    }

    /// The three entries of the site's reduction test, in its order.
    static func entries() throws -> [FormalItem] {
        [
            try item("theorem", rom, theoremID, covers: "statement"),
            try item("theorem", sim, milestoneID),
            try item("definition", def, definitionID),
        ]
    }

    // MARK: Wording and status

    @Test("label: status as given, part marked, bare when unknown")
    func label() throws {
        let statement = try Self.item("theorem", Self.rom, Self.theoremID, covers: "statement")
        let part = try Self.item("theorem", Self.rom, Self.theoremID, covers: "part")
        #expect(FormalLinks.label(statement, joint: "proved") == "Lean: proved")
        #expect(FormalLinks.label(part, joint: "proved") == "Lean: part, proved")
        #expect(FormalLinks.label(statement, joint: nil) == "Lean")
        #expect(FormalLinks.label(part, joint: nil) == "Lean: part")
        let definition = try Self.item("definition", Self.def, Self.definitionID)
        #expect(FormalLinks.label(definition, joint: "proved") == "Formal definition")
    }

    @Test("entry status: only for the declaration the page names")
    func entryStatus() throws {
        let status = Self.snapshot()
        #expect(status.status(of: try Self.item("theorem", Self.rom, Self.theoremID)) == "Proved")
        // A valid id whose snapshot record is another theorem certifies nothing.
        #expect(status.status(of: try Self.item("theorem", Self.sim, Self.theoremID)) == nil)
        #expect(status.status(of: try Self.item("definition", Self.rom, Self.theoremID)) == nil)
        #expect(FormalStatusSnapshot.empty.status(
            of: try Self.item("theorem", Self.rom, Self.theoremID)) == nil)
    }

    @Test("joint status: proved only when every theorem is")
    func jointStatus() throws {
        let entries = try Self.entries()
        #expect(Self.snapshot(milestone: "Proved").jointStatus(of: entries) == "proved")
        #expect(Self.snapshot(milestone: "Open").jointStatus(of: entries) == "open")
        #expect(Self.snapshot(milestone: "Disproved").jointStatus(of: entries) == "disproved")
        // One theorem the snapshot lacks: no status at all.
        let missing = FormalStatusSnapshot(records: Self.snapshot().records.filter {
            $0.key != Self.milestoneID
        })
        #expect(missing.jointStatus(of: entries) == nil)
        // The milestones proved but the goal Open: never "proved".
        #expect(Self.snapshot(milestone: "Proved", goal: "Open").jointStatus(of: entries) == "open")
        // A definition alone has no status.
        #expect(Self.snapshot().jointStatus(of: Array(entries.suffix(1))) == nil)
    }

    @Test("reduction line: first entry linked, joint status, theorems counted")
    func metaPart() throws {
        let entries = try Self.entries()
        func link(_ label: String) -> String {
            "[\(label)](<https://prove2.me/theorems/\(Self.theoremID)> "
                + "\"\(Self.rom) on prove2.me, +1 milestone\")"
        }
        // The goal is Proved, the milestone Open: the page is not "proved".
        #expect(FormalLinks.metaPart(entries, status: Self.snapshot()) == link("Lean: open"))
        #expect(FormalLinks.metaPart(entries, status: Self.snapshot(milestone: "Proved"))
            == link("Lean: proved"))
        #expect(FormalLinks.metaPart(entries, status: .empty) == link("Lean"))
        #expect(FormalLinks.metaPart([], status: Self.snapshot()) == nil)
        #expect(FormalLinks.tooltip(entries[0], more: 2)
            == "\(Self.rom) on prove2.me, +2 milestones")
    }

    @Test("the formalization goes after the sources and before the security loss")
    func metaPartPosition() throws {
        let fm = Frontmatter.parse("""
            ---
            type: reduction
            class: fully-black-box
            model: rom
            source:
              - "[[PS96 - Security Proofs for Signature Schemes|PS96]]"
            security-loss: "factor $q_H$"
            ---

            """)
        let entries = try Self.entries()
        let formal = try #require(FormalLinks.metaPart(entries, status: Self.snapshot()))
        let parts = RelationMeta.parts(
            for: fm, manifest: .empty, labels: .empty, formal: formal)
        #expect(parts.count == 5)
        #expect(parts[parts.count - 2] == formal)
        #expect(parts.last?.hasPrefix("security loss") == true)
        // Without one, the line is as it was.
        #expect(RelationMeta.parts(for: fm, manifest: .empty, labels: .empty).count == 4)
    }

    @Test("a barrier's line takes no formalization")
    func barrierHasNone() {
        let fm = Frontmatter.parse("---\ntype: barrier\nstrength: unconditional\n---\n")
        #expect(RelationMeta.parts(for: fm, manifest: .empty, labels: .empty, formal: "[Lean](<x>)")
            == ["Unconditional"])
    }

    // MARK: Reading the manifest and the snapshot

    static let manifest = RelationsManifest.decode(Data("""
        {
          "version": 1,
          "objects": [
            { "id": "b", "kind": "object", "type": "primitive",
              "page": "content/Primitives/b-page.md", "slug": "b-page",
              "title": "B", "aliases": [], "unlisted": false,
              "formal": [ { "kind": "definition", "lean": "\(def)", "prove2me": "\(definitionID)" } ] },
            { "id": "b-sec", "kind": "variant", "type": "primitive",
              "page": "content/Primitives/b-page.md", "slug": "b-page", "anchor": "#sec", "of": "b",
              "title": "Sec", "aliases": [], "unlisted": false,
              "formal": [ { "kind": "theorem", "lean": "\(sim)", "prove2me": "\(milestoneID)" } ] },
            { "id": "b-sec-too", "kind": "variant", "type": "primitive",
              "page": "content/Primitives/b-page.md", "slug": "b-page", "anchor": "#sec", "of": "b",
              "title": "Sec", "aliases": [], "unlisted": false,
              "formal": [ { "kind": "theorem", "lean": "\(rom)", "prove2me": "\(theoremID)" } ] },
            { "id": "b-loose", "kind": "variant", "type": "primitive",
              "page": "content/Primitives/b-page.md", "slug": "b-page", "of": "b",
              "title": "Loose", "aliases": [], "unlisted": false,
              "formal": [ { "kind": "theorem", "lean": "\(rom)", "prove2me": "\(theoremID)" } ] },
            { "id": "a", "kind": "object", "type": "primitive",
              "page": "content/Primitives/a.md", "slug": "a",
              "title": "A", "aliases": [], "unlisted": false,
              "formal": "CryptoCity.Reserved" }
          ],
          "reductions": [
            { "id": "red-a-to-b", "kind": "implication", "hypotheses": ["a"], "conclusion": "b",
              "class": "fully-black-box", "model": "rom", "source": ["[[KEY - Paper Title|KEY]]"],
              "securityLoss": "$O(q)$ loss", "status": "draft",
              "page": "content/Reductions/a-to-b.md", "slug": "a-to-b", "title": "A ⇒ B",
              "rationale": { "formal": "Proved for a fixed group." },
              "formal": [
                { "kind": "theorem", "lean": "\(rom)", "prove2me": "\(theoremID)", "covers": "statement" },
                { "kind": "theorem", "lean": "X.upper", "prove2me": "A2116C31-7349-5F74-89C9-F88FABE7590A" },
                { "kind": "lemma", "lean": "X.lemma", "prove2me": "\(theoremID)" },
                { "kind": "theorem", "lean": "\(sim)", "prove2me": "\(milestoneID)" }
              ] }
          ]
        }
        """.utf8))

    @Test("the manifest's formal lists keep their order and drop what the site would skip")
    func manifestDecoding() throws {
        let manifest = Self.manifest
        #expect(manifest.diagnostic == nil)
        let relation = try #require(manifest.relation(onPage: "Reductions/a-to-b.md"))
        // An upper-case id and an unknown kind are skipped; the rest stay in order.
        #expect(relation.formal.map(\.lean) == [Self.rom, Self.sim])
        #expect(relation.formal.first?.covers == .statement)
        #expect(relation.formal.last?.covers == nil)
        #expect(relation.rationale["formal"] == "Proved for a fixed group.")
        #expect(manifest.object("b")?.formal.map(\.kind) == [.definition])
        // The field's reserved string form, from before the wiki used it.
        #expect(manifest.object("a")?.formal == [])
        #expect(manifest.object("a") != nil, "a bad formal costs the list, not the object")
    }

    @Test("prove2.me ids are lower-case UUIDs")
    func ids() {
        #expect(FormalItem.isProve2meID(Self.theoremID))
        #expect(!FormalItem.isProve2meID(Self.theoremID.uppercased()))
        #expect(!FormalItem.isProve2meID(String(Self.theoremID.dropLast())))
        #expect(!FormalItem.isProve2meID(Self.theoremID.replacingOccurrences(of: "-", with: "0")))
        #expect(!FormalItem.isProve2meID("../../a2116c31-7349-5f74-89c9-f88fabe75"))
        #expect(FormalItem(kind: "theorem", lean: "", prove2me: Self.theoremID, covers: nil) == nil)
    }

    @Test("the snapshot skips records of an unknown kind, and anything malformed is empty")
    func snapshotDecoding() {
        let status = FormalStatusSnapshot.decode(Data("""
            { "items": {
              "x": { "kind": "lemma", "lean": "A.b", "status": "Proved" },
              "y": { "kind": "theorem", "lean": 3, "status": "Open" },
              "z": "Proved"
            } }
            """.utf8))
        #expect(status.records.keys.sorted() == ["y"])
        #expect(status.records["y"] == FormalStatusSnapshot.Record(
            kind: .theorem, lean: nil, status: "Open"))
        #expect(FormalStatusSnapshot.decode(Data("[]".utf8)) == .empty)
        #expect(FormalStatusSnapshot.decode(Data("not json".utf8)) == .empty)
        let missing = URL(fileURLWithPath: NSTemporaryDirectory())
            .appending(path: "ccwiki-no-clone-\(UUID().uuidString)")
        #expect(FormalStatusSnapshot.load(cloneRoot: missing) == .empty)
    }

    // MARK: Object pages

    @Test("object page: a line for the page, and one per variant heading")
    func objectLines() throws {
        let lines = FormalLinks.objectLines(
            onPage: "Primitives/b-page.md", manifest: Self.manifest, status: Self.snapshot())
        // The page's own line, then the heading two variants share; the
        // variant with no anchor has nowhere to go.
        #expect(lines.map(\.anchor) == [nil, "sec"])
        let definition = FormalLinks.Link(
            prefix: "Formal definition: ", text: Self.def,
            href: "https://prove2.me/theorems/\(Self.definitionID)",
            title: "\(Self.def) on prove2.me")
        #expect(lines.first?.links == [definition])
        #expect(lines.last?.links.map(\.text) == ["Lean: open", "Lean: proved"])
        #expect(lines.last?.links.map(\.title) == ["\(Self.sim) on prove2.me", "\(Self.rom) on prove2.me"])
        #expect(lines.last?.links.allSatisfy(\.prefix.isEmpty) == true)

        #expect(FormalLinks.objectLines(
            onPage: "Reductions/a-to-b.md", manifest: Self.manifest, status: Self.snapshot()).isEmpty)
        #expect(FormalLinks.objectLines(
            onPage: "Primitives/a.md", manifest: Self.manifest, status: Self.snapshot()).isEmpty)
    }

    // MARK: Render requests

    @Test("a reduction's request carries the formalization in its line; an object's, as lines")
    func renderRequests() throws {
        let (index, root) = try RelationMetaTests.makeIndex()
        defer { try? FileManager.default.removeItem(at: root) }
        var renderer = PageRenderer(index: index)
        renderer.relations = Self.manifest
        renderer.formalStatus = Self.snapshot(milestone: "Proved")

        let reduction = renderer.request(for: try #require(index.pages["Reductions/a-to-b.md"]))
        let formal = "[Lean: proved](<https://prove2.me/theorems/\(Self.theoremID)> "
            + "\"\(Self.rom) on prove2.me, +1 milestone\")"
        #expect(reduction.markdown.contains(
            "[[KEY - Paper Title|KEY]]" + RelationMeta.separator + formal
                + RelationMeta.separator + "security loss: $O(q)$ loss " + RelationMeta.marker))
        #expect(reduction.formal.isEmpty)
        // A link to the web is not a wiki link: nothing to resolve, nothing broken.
        #expect(reduction.notices.map(\.text) == ["1 link on this page has no target."])
        let reductionPayload = try #require(
            JSONSerialization.jsonObject(with: Data(reduction.jsonPayload().utf8)) as? [String: Any])
        #expect(reductionPayload["formal"] == nil)

        let object = renderer.request(for: try #require(index.pages["Primitives/b-page.md"]))
        #expect(object.markdown == index.pages["Primitives/b-page.md"]?.body,
                "an object page's lines are not spliced into its Markdown")
        #expect(object.formal.map(\.anchor) == [nil, "sec"])
        let payload = try #require(
            JSONSerialization.jsonObject(with: Data(object.jsonPayload().utf8)) as? [String: Any])
        let lines = try #require(payload["formal"] as? [[String: Any]])
        #expect(lines.count == 2)
        #expect(lines[0]["anchor"] == nil)
        #expect(lines[1]["anchor"] as? String == "sec")
        let first = try #require((lines[0]["links"] as? [[String: String]])?.first)
        #expect(first == [
            "prefix": "Formal definition: ", "text": Self.def,
            "href": "https://prove2.me/theorems/\(Self.definitionID)",
            "title": "\(Self.def) on prove2.me",
        ])
    }

    @Test("the editor's preview shows the formalizations as the reader does")
    func editorPreviewMatchesReader() throws {
        let (index, root) = try RelationMetaTests.makeIndex()
        defer { try? FileManager.default.removeItem(at: root) }
        let status = Self.snapshot(milestone: "Proved")
        var reader = PageRenderer(index: index)
        reader.relations = Self.manifest
        reader.formalStatus = status
        reader.buildsPreviews = false
        let overlay = PreviewOverlay(index: index, generation: 1, review: nil)

        for path in ["Reductions/a-to-b.md", "Primitives/b-page.md"] {
            let page = try #require(index.pages[path])
            let shown = reader.request(for: page)
            let preview = overlay.request(
                for: page, hiddenPaths: [], relations: Self.manifest, labels: .empty,
                formalStatus: status)
            #expect(preview.markdown == shown.markdown, "\(path): the line and its status")
            #expect(preview.formal == shown.formal, "\(path): the object-page lines")
        }
        let reduction = overlay.request(
            for: try #require(index.pages["Reductions/a-to-b.md"]), hiddenPaths: [],
            relations: Self.manifest, labels: .empty, formalStatus: status)
        #expect(reduction.markdown.contains("[Lean: proved](<https://prove2.me/theorems/"))
        let object = overlay.request(
            for: try #require(index.pages["Primitives/b-page.md"]), hiddenPaths: [],
            relations: Self.manifest, labels: .empty, formalStatus: status)
        #expect(object.formal.map(\.anchor) == [nil, "sec"])
    }

    // MARK: The formalization brief

    @Test("a reduction is open until its whole Statement is formalized and proved")
    func briefIsOpen() throws {
        let relation = try #require(Self.manifest.relation(onPage: "Reductions/a-to-b.md"))
        #expect(!FormalizationBrief.isOpen(relation, status: Self.snapshot(milestone: "Proved")))
        #expect(FormalizationBrief.isOpen(relation, status: Self.snapshot(milestone: "Open")))
        #expect(FormalizationBrief.isOpen(relation, status: .empty), "a status not known is not proved")
    }

    @Test("the brief states the result, what is formalized, the page, and defers to prove2.me")
    func briefText() throws {
        let (index, root) = try RelationMetaTests.makeIndex()
        defer { try? FileManager.default.removeItem(at: root) }
        let page = try #require(index.pages["Reductions/a-to-b.md"])
        let relation = try #require(Self.manifest.relation(onPage: page.path))
        let brief = FormalizationBrief.text(
            for: relation, page: page, manifest: Self.manifest,
            labels: RelationLabels(manifest: Self.manifest, index: nil),
            status: Self.snapshot(),
            siteURL: { slug, anchor in
                URL(string: "https://cryptology.city/\(slug)" + (anchor.map { "#" + $0 } ?? ""))
            })
        #expect(brief.hasPrefix("# Formalize on prove2.me: "))
        #expect(brief.contains("https://github.com/prove2me/prove2me_workspace"))
        #expect(brief.contains("Leave the proposal as a Draft"))
        #expect(brief.contains("- Page: https://cryptology.city/Reductions/a-to-b"))
        #expect(brief.contains("- Model: rom"))
        #expect(brief.contains("Hypothesis:\n- "))
        #expect(brief.contains("Conclusion:\n- B (`b`): https://cryptology.city/b-page"))
        #expect(brief.contains("Together these formalize the whole Statement."))
        #expect(brief.contains("How they differ: Proved for a fixed group."))
        #expect(brief.contains("- theorem `\(Self.rom)`, Proved: https://prove2.me/theorems/\(Self.theoremID)"))
        #expect(brief.contains("- theorem `\(Self.sim)`, Open: "))
        #expect(brief.contains("````markdown\n# A ⇒ B"))
        #expect(brief.contains("`CryptologyCity` namespace"))
    }

    @Test("a status snapshot that changed renders every page again")
    func snapshotChange() {
        let old = ContentFingerprints(pages: ["a.md": "1"], manifest: "m", macros: "t", formalStatus: "s1")
        let new = ContentFingerprints(pages: ["a.md": "1"], manifest: "m", macros: "t", formalStatus: "s2")
        let changes = LibraryChanges.between(old, new)
        #expect(changes.formalStatusChanged)
        #expect(!changes.isEmpty)
        #expect(changes.changedFiles.isEmpty && !changes.manifestChanged)
        #expect(LibraryChanges.between(new, new) == LibraryChanges.none)
        let appeared = LibraryChanges.between(
            ContentFingerprints(pages: [:], manifest: nil, macros: nil),
            ContentFingerprints(pages: [:], manifest: nil, macros: nil, formalStatus: "s"))
        #expect(appeared.formalStatusChanged)
    }
}
