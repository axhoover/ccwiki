import Foundation

/// A machine-checked counterpart of a wiki page on [prove2.me](https://prove2.me):
/// one Lean theorem or definition, as `relations.json` lists it under `formal`
/// on a reduction, an object or a variant (the wiki's `docs/relations-json.md`
/// § `formal`, `schema/README.md` § Formalizations).
///
/// The manifest is read rather than the page's frontmatter: `formal` is a list
/// of mappings, which `Frontmatter` deliberately does not parse, and the
/// manifest already splits a page's entries between the page and its variants,
/// as the site's `formalLinks.ts` does. Its status is not here: it changes on
/// prove2.me, so it lives in `FormalStatusSnapshot`.
struct FormalItem: Sendable, Hashable {
    enum Kind: String, Sendable { case theorem, definition }

    /// How much of a reduction page's Statement the page's items formalize
    /// together. Only on a reduction page's first entry.
    enum Covers: String, Sendable { case statement, part }

    let kind: Kind
    /// The Lean theorem name, or the Lean definition file's name.
    let lean: String
    /// The item's prove2.me id, a lower-case UUID.
    let prove2me: String
    let covers: Covers?

    /// The item's public page. Theorems and definitions share the route.
    var url: String { "https://prove2.me/theorems/\(prove2me)" }

    /// A manifest record, or nil when it is not one the site would link: an
    /// unknown kind, no Lean name, or an id that is not a lower-case UUID
    /// (`formalLinks.ts`, `formalEntries`, skips the same).
    init?(kind: String, lean: String, prove2me: String, covers: String?) {
        guard let kind = Kind(rawValue: kind), !lean.isEmpty,
              Self.isProve2meID(prove2me)
        else { return nil }
        self.kind = kind
        self.lean = lean
        self.prove2me = prove2me
        self.covers = covers.flatMap(Covers.init(rawValue:))
    }

    /// `^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$`,
    /// the wiki's `PROVE2ME_ID`. Checked because the id goes into a URL.
    static func isProve2meID(_ id: String) -> Bool {
        let bytes = Array(id.utf8)
        guard bytes.count == 36 else { return false }
        for (i, b) in bytes.enumerated() {
            if [8, 13, 18, 23].contains(i) {
                guard b == UInt8(ascii: "-") else { return false }
            } else {
                guard (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(b)
                    || (UInt8(ascii: "a")...UInt8(ascii: "f")).contains(b)
                else { return false }
            }
        }
        return true
    }
}

/// The prove2.me status of every item the wiki links: `.formal/status.json`,
/// which the wiki's `scripts/sync-formal-status.mjs` rewrites weekly. The site
/// reads it at build time and never asks prove2.me (whose API needs a key);
/// CCwiki reads the clone's copy, so the status shown is the one the site
/// built from the same commit, and reading stays offline.
///
/// Like the manifest, it never throws: a missing or unreadable file is an
/// empty snapshot, and every item is then linked without a status, as the
/// site links an item the snapshot lacks.
struct FormalStatusSnapshot: Sendable, Equatable {

    struct Record: Sendable, Equatable {
        let kind: FormalItem.Kind
        let lean: String?
        /// `Open`, `Proved` or `Disproved`; definitions have none.
        let status: String?
    }

    static let displayPath = ".formal/status.json"
    static let empty = FormalStatusSnapshot(records: [:])

    /// By prove2.me id.
    let records: [String: Record]

    static func load(cloneRoot: URL) -> FormalStatusSnapshot {
        guard let data = try? Data(contentsOf: cloneRoot.appending(path: displayPath))
        else { return .empty }
        return decode(data)
    }

    /// `{ "version": 1, "items": { id: { kind, lean, status? } } }`. A record
    /// of an unknown kind is skipped, and a field of the wrong type reads as
    /// absent, as `loadFormalStatus` reads them.
    static func decode(_ data: Data) -> FormalStatusSnapshot {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = root["items"] as? [String: Any]
        else { return .empty }
        var records: [String: Record] = [:]
        for (id, value) in items {
            guard let record = value as? [String: Any],
                  let kind = (record["kind"] as? String).flatMap(FormalItem.Kind.init(rawValue:))
            else { continue }
            records[id] = Record(
                kind: kind, lean: record["lean"] as? String, status: record["status"] as? String)
        }
        return FormalStatusSnapshot(records: records)
    }

    /// The item's status, or nil when the snapshot has none for it. A record
    /// under the same id but of another kind or Lean name does not count: the
    /// status shown must be the status of the declaration the page names
    /// (`entryStatus`).
    func status(of item: FormalItem) -> String? {
        guard let record = records[item.prove2me], record.kind == item.kind,
              record.lean == item.lean
        else { return nil }
        return record.status
    }

    /// The status of the theorems among `items` together, lower-cased:
    /// "proved" only when every one is Proved; "disproved" when any is
    /// Disproved, else "open" when any is Open; nil when any has no known
    /// status, or there are none (`jointStatus`).
    func jointStatus(of items: [FormalItem]) -> String? {
        let theorems = items.filter { $0.kind == .theorem }
        guard !theorems.isEmpty else { return nil }
        var all: [String] = []
        for theorem in theorems {
            guard let status = status(of: theorem) else { return nil }
            all.append(status)
        }
        if all.contains("Disproved") { return "disproved" }
        if all.contains("Open") { return "open" }
        return all.allSatisfy { $0 == "Proved" } ? "proved" : nil
    }
}

/// The links from a page to its formalizations, worded as the site words
/// them: a port of the wiki's `quartz/plugins/transformers/formalLinks.ts`.
///
/// A reduction page shows its first item as a part of the relation-meta line
/// (`RelationMeta`), after the sources:
///
/// ```
/// Implication · fully black-box reduction · random oracle model · PS96 · Lean: proved
/// ```
///
/// An object page gets a line of the same style under its H1 for the page's
/// own items, and under a variant's heading for that variant's:
///
/// ```
/// ## Schnorr signatures
/// Formal definition: CryptologyCity_SchnorrROM
/// ```
///
/// The object-page lines go to the web view as data and are inserted after
/// render (`ccwiki.js`, `insertFormalLines`), not spliced into the Markdown:
/// a variant's line sits under its heading, mid-page, and `SourceLineMap`
/// knows of exactly one inserted run. `FormalizationTests` ports the cases of
/// `formalLinks.test.ts`.
enum FormalLinks {

    /// One link of an object page's line: `prefix`, then the link.
    struct Link: Sendable, Equatable {
        /// Plain text before the link: "Formal definition: " for a definition.
        let prefix: String
        let text: String
        let href: String
        /// The tooltip.
        let title: String
    }

    /// One line of an object page.
    struct Line: Sendable, Equatable {
        /// The id of the heading the line goes under; nil for the line under
        /// the H1.
        let anchor: String?
        let links: [Link]
    }

    /// The visible text of a theorem's or a reduction's link: "Lean: part,
    /// proved". `covers: part` adds "part"; `joint` is the status to show.
    static func label(_ item: FormalItem, joint: String?) -> String {
        guard item.kind == .theorem else { return "Formal definition" }
        let qualifiers = [item.covers == .part ? "part" : "", joint ?? ""]
            .filter { !$0.isEmpty }
        return qualifiers.isEmpty ? "Lean" : "Lean: " + qualifiers.joined(separator: ", ")
    }

    /// The tooltip: the Lean name, and how many more theorems the page lists.
    static func tooltip(_ item: FormalItem, more: Int) -> String {
        let rest = more > 0 ? ", +\(more) milestone\(more > 1 ? "s" : "")" : ""
        return "\(item.lean) on prove2.me\(rest)"
    }

    /// The part of a reduction page's relation-meta line, as markdown: a link
    /// to the first item, titled with its Lean name and the number of further
    /// theorems. The status is the joint status of every theorem the page
    /// lists, since `covers` describes what they prove together. Nil when the
    /// page lists none.
    ///
    /// The destination is a validated prove2.me URL and the title a Lean name
    /// (dot-separated identifiers, no `"`), so neither needs escaping.
    static func metaPart(_ items: [FormalItem], status: FormalStatusSnapshot) -> String? {
        guard let first = items.first else { return nil }
        let more = items.dropFirst().count { $0.kind == .theorem }
        let text = label(first, joint: status.jointStatus(of: items))
        return "[\(text)](<\(first.url)> \"\(tooltip(first, more: more))\")"
    }

    /// The links of one object-page line: "Formal definition: <Lean name>"
    /// per definition, "Lean: proved" per theorem (its Lean name in the
    /// tooltip), in the order the page lists them (`formalParagraph`).
    static func links(_ items: [FormalItem], status: FormalStatusSnapshot) -> [Link] {
        items.map { item in
            switch item.kind {
            case .definition:
                Link(prefix: "Formal definition: ", text: item.lean, href: item.url,
                     title: "\(item.lean) on prove2.me")
            case .theorem:
                Link(prefix: "",
                     text: label(item, joint: status.status(of: item)?.lowercased()),
                     href: item.url, title: tooltip(item, more: 0))
            }
        }
    }

    /// The lines of the object page at `path`: the page's own items under its
    /// H1, first, then each variant's under the heading its anchor names.
    /// Variants that share a heading share its line, as on the site. Empty on
    /// any page that is not an object page, or lists no formalization.
    static func objectLines(
        onPage path: String, manifest: RelationsManifest, status: FormalStatusSnapshot
    ) -> [Line] {
        var host: [FormalItem] = []
        var byHeading: [(anchor: String, items: [FormalItem])] = []
        for id in manifest.objectIDs(onPage: path) {
            guard let object = manifest.object(id), !object.formal.isEmpty else { continue }
            guard object.isVariant else {
                host += object.formal
                continue
            }
            // A variant with no anchor has no heading to go under; the
            // site leaves its items out too.
            guard let anchor = object.anchor else { continue }
            if let i = byHeading.firstIndex(where: { $0.anchor == anchor }) {
                byHeading[i].items += object.formal
            } else {
                byHeading.append((anchor, object.formal))
            }
        }
        var lines: [Line] = []
        if !host.isEmpty { lines.append(Line(anchor: nil, links: links(host, status: status))) }
        for heading in byHeading {
            lines.append(Line(anchor: heading.anchor, links: links(heading.items, status: status)))
        }
        return lines
    }
}
