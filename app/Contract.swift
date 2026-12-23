// Contract.swift: the one way any app opens its settings page here, and the one gate for what may load.
//   mantrabrowser://open?address=<the page, percent-encoded>&title=<the window's title, percent-encoded>
// Only http pages of this Mac (127.0.0.1) are ever shown.
import Foundation

struct Page: Equatable { let address: String, title: String? }

enum Contract {
    static func page(from url: URL) -> Page? {
        guard url.scheme?.lowercased() == "mantrabrowser", url.host?.lowercased() == "open",
              let q = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let a = q.first(where: { $0.name == "address" })?.value, isLocal(a) else { return nil }
        let t = (q.first { $0.name == "title" }?.value ?? "").components(separatedBy: .controlCharacters).joined()
            .trimmingCharacters(in: .whitespaces)
        return Page(address: a, title: t.isEmpty ? nil : String(t.prefix(80)))
    }

    static func isLocal(_ s: String) -> Bool {
        guard !s.contains("\\"), s.rangeOfCharacter(from: .whitespacesAndNewlines) == nil,
              let c = URLComponents(string: s) else { return false }
        return c.scheme?.lowercased() == "http" && c.host == "127.0.0.1" && c.user == nil && c.password == nil
    }

    /// What a frame may navigate to: a local page, or Chromium's own empty documents (about:blank, about:srcdoc).
    static func mayLoad(_ s: String) -> Bool { isLocal(s) || s == "about:blank" || s == "about:srcdoc" }

    /// A link out of the settings page that he clicked: it goes to his default browser.
    static func isWeb(_ s: String) -> Bool { ["http", "https"].contains(URLComponents(string: s)?.scheme?.lowercased() ?? "") }
}
