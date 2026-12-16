import Foundation

struct HelpSection: Decodable, Identifiable {
    let id: String
    let title: String
    let body: String?
    let steps: [String]?
    let bullets: [String]?
}

struct HelpArticle: Decodable, Identifiable {
    let id: String
    let group: String
    let title: String
    let summary: String
    let keywords: [String]
    let sections: [HelpSection]

    func matches(_ query: String) -> Bool {
        let words = query.split(whereSeparator: \.isWhitespace)
        let text = ([title, summary] + keywords + sections.flatMap { [$0.title, $0.body ?? ""] + ($0.steps ?? []) + ($0.bullets ?? []) }).joined(separator: " ")
        return words.allSatisfy { text.localizedStandardContains(String($0)) }
    }
}

struct HelpGroup: Decodable, Identifiable {
    let id: String
    let title: String
}

struct HelpBook: Decodable {
    let language: String
    let title: String
    let notice: String
    let groups: [HelpGroup]
    let articles: [HelpArticle]

    func article(_ id: String) -> HelpArticle? { articles.first { $0.id == id } }
    func contains(_ destination: HelpDestination) -> Bool {
        guard let article = article(destination.articleID) else { return false }
        return destination.anchor.map { anchor in article.sections.contains { $0.id == anchor } } ?? true
    }
}

struct HelpDestination: Equatable {
    var articleID: String
    var anchor: String?

    init(_ articleID: String, anchor: String? = nil) {
        self.articleID = articleID
        self.anchor = anchor
    }

    init?(url: URL) {
        guard url.scheme == "metatron-help", let topic = url.host, !topic.isEmpty,
              url.user == nil, url.password == nil, url.port == nil,
              url.path.isEmpty, url.query == nil else { return nil }
        articleID = topic
        anchor = url.fragment
    }
}

enum HelpCatalog {
    static func language(for language: AppLanguage) -> String { language.resolved == .es ? "es" : "en" }
    private static var resourceBundle: Bundle {
        #if SWIFT_PACKAGE
        Bundle.module
        #else
        Bundle.main
        #endif
    }
    static func demoCSV() throws -> Data {
        guard let url = resourceBundle.url(forResource: "demostracion", withExtension: "csv", subdirectory: "HelpContent") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try Data(contentsOf: url)
    }
    static func load(_ language: String) throws -> HelpBook {
        let bundle = resourceBundle
        guard ["es", "en"].contains(language),
              let url = bundle.url(forResource: language, withExtension: "json", subdirectory: "HelpContent") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(HelpBook.self, from: Data(contentsOf: url))
    }
    // The two small books are immutable and loaded once, including when the UI language changes.
    static let books: [String: HelpBook] = ["es", "en"].reduce(into: [:]) { books, code in
        books[code] = try? load(code)
    }
    static func book(for language: AppLanguage) -> HelpBook? { books[self.language(for: language)] }

    static func workspaceTopic(_ section: String) -> String {
        switch section {
        case "recipes": "recipes"
        case "automation": "automation"
        case "activity": "activity"
        case "compare": "compare"
        case "library": "library"
        case "assistant": "assistant"
        case "performance": "requirements"
        default: "convert"
        }
    }
    static func settingsTopic(_ pane: SettingsPane) -> String {
        switch pane {
        case .organization: "organize"
        case .output: "saving"
        case .quality: "images"
        case .automation: "automation"
        case .engines: "requirements"
        case .documents: "documents"
        case .general, .appearance, .actions: "context"
        case .about: "start"
        }
    }
}
