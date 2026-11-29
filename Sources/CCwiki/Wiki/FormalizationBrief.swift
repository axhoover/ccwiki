import Foundation

/// Wiki → Copy Formalization Brief (plans/formalizations.md §4.4): a
/// reduction page's result, as Markdown, for an agent the maintainer runs in a
/// `prove2me_workspace` to draft a prove2.me mission proposal from.
///
/// The brief states the result and points at prove2.me's own skill for how
/// to formalize and upload it; it restates none of prove2.me's rules, which
/// are prove2.me's to change, as the ingestion prompt defers to the wiki's
/// contract. Nothing is sent anywhere: the command copies the text.
enum FormalizationBrief {

    /// Whether the page's result is still worth formalizing: it lists no
    /// formalization, or one that covers only part of the Statement, or
    /// whose theorems are not all known to be Proved.
    static func isOpen(_ relation: Relation, status: FormalStatusSnapshot) -> Bool {
        guard let first = relation.formal.first else { return true }
        return first.covers != .statement || status.jointStatus(of: relation.formal) != "proved"
    }

    /// The brief for the reduction on `page`. `siteURL` gives a slug's page on
    /// cryptology.city, with an optional heading anchor.
    static func text(
        for relation: Relation, page: WikiPage, manifest: RelationsManifest,
        labels: RelationLabels, status: FormalStatusSnapshot,
        siteURL: (_ slug: String, _ anchor: String?) -> URL?
    ) -> String {
        func objectLine(_ id: String) -> String {
            let name = labels.label(id)
            guard let object = manifest.object(id),
                  let url = siteURL(object.slug, object.anchor)
            else { return "- \(name) (`\(id)`)" }
            return "- \(name) (`\(id)`): \(url.absoluteString)"
        }

        var out: [String] = []
        out.append("# Formalize on prove2.me: \(labels.statement(relation))")
        out.append("")
        out.append("""
            Draft a prove2.me mission proposal that formalizes this result from \
            Cryptology City in Lean 4. Follow prove2.me's own skill for how: \
            `SKILL.md` and `references/mission_captain.md` in \
            https://github.com/prove2me/prove2me_workspace (or \
            https://prove2.me/start.md). Leave the proposal as a Draft: the \
            maintainer audits each item and submits it on prove2.me.
            """)
        out.append("")

        out.append("## The result")
        out.append("")
        if let url = siteURL(page.slug, nil) { out.append("- Page: \(url.absoluteString)") }
        out.append("- Kind: \(relation.kind.title.lowercased())")
        if !relation.reductionClass.isEmpty {
            out.append("- Reduction class: \(relation.reductionClass)")
        }
        if !relation.model.isEmpty { out.append("- Model: \(relation.model)") }
        if !relation.securityLoss.isEmpty { out.append("- Security loss: \(relation.securityLoss)") }
        if !relation.source.isEmpty {
            out.append("- Sources: " + relation.source.joined(separator: ", "))
        }
        out.append("")
        out.append(relation.hypotheses.count == 1
            ? "Hypothesis:" : "Hypotheses, all required together:")
        out.append(contentsOf: relation.hypotheses.map(objectLine))
        out.append("")
        out.append("Conclusion:")
        out.append(objectLine(relation.conclusion))
        out.append("")

        out.append("## Already formalized")
        out.append("")
        if relation.formal.isEmpty {
            out.append("Nothing: the page lists no prove2.me item.")
        } else {
            if let covers = relation.formal.first?.covers {
                out.append(covers == .statement
                    ? "Together these formalize the whole Statement."
                    : "Together these formalize only part of the Statement.")
            }
            if let why = relation.rationale["formal"] { out.append("How they differ: \(why)") }
            for item in relation.formal {
                let state = status.status(of: item).map { ", \($0)" } ?? ""
                out.append("- \(item.kind.rawValue) `\(item.lean)`\(state): \(item.url)")
            }
        }
        out.append("")

        out.append("## The page")
        out.append("")
        out.append("The page as the wiki writes it, frontmatter removed. Its Statement is what to formalize.")
        out.append("")
        out.append("````markdown")
        out.append(page.body.trimmingCharacters(in: .whitespacesAndNewlines))
        out.append("````")
        out.append("")

        out.append("## Cryptology City conventions")
        out.append("")
        out.append("""
            - Declarations go in the `CryptologyCity` namespace. Reuse the \
            published `CryptologyCity` definitions (search prove2.me's \
            definitions for `CryptologyCity`) as `reference` items rather than \
            restating them.
            - Tag items `cryptology-city`, and give each a `source` that cites the \
            page above and the paper it cites.
            - Once the items are published, the wiki page lists them in its \
            frontmatter `formal`, the goal first with `covers: statement` or \
            `covers: part`, and says how the Lean statement differs from the \
            page's in `rationale.formal` (the wiki's `schema/README.md` \
            § Formalizations). That is a separate wiki pull request.
            """)
        return out.joined(separator: "\n") + "\n"
    }
}
