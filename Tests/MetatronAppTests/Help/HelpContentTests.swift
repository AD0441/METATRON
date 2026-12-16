import Foundation
import Testing
import MetatronCore
import MetatronWorkflow
@testable import Metatron

@Suite(.serialized) @MainActor struct HelpContentTests {
    @Test func bothBooksHaveEquivalentTasksStepsAndWorkingLinks() throws {
        let es = try HelpCatalog.load("es"), en = try HelpCatalog.load("en")
        #expect(es.language == "es")
        #expect(en.language == "en")
        #expect(es.articles.count >= 21)
        #expect(es.groups.map(\.id) == en.groups.map(\.id))
        #expect(es.articles.map(\.id) == en.articles.map(\.id))
        for book in [es, en] {
            #expect(Set(book.articles.map(\.id)).count == book.articles.count)
            for article in book.articles {
                #expect(book.groups.contains { $0.id == article.group })
                #expect(!article.title.isEmpty && !article.summary.isEmpty)
                #expect(Set(article.sections.map(\.id)).count == article.sections.count)
                let other = try #require((book.language == "es" ? en : es).article(article.id))
                #expect(article.sections.map(\.id) == other.sections.map(\.id))
                for (section, translation) in zip(article.sections, other.sections) {
                    #expect(section.steps?.count == translation.steps?.count)
                    #expect(section.bullets?.count == translation.bullets?.count)
                    let text = ([section.body ?? ""] + (section.steps ?? []) + (section.bullets ?? [])).joined(separator: " ")
                    for match in text.matches(of: /metatron-help:\/\/[a-z-]+(?:\#[a-z-]+)?/) {
                        let url = try #require(URL(string: String(match.output)))
                        let destination = try #require(HelpDestination(url: url))
                        #expect(book.contains(destination), "Broken help link: \(url)")
                    }
                }
            }
        }
        for language in [AppLanguage.es, .en] {
            let book = try #require(HelpCatalog.book(for: language))
            #expect(book.contains(HelpDestination("glossary", anchor: "markdown")))
            #expect(book.contains(HelpDestination("glossary", anchor: "verification")))
            for section in ["convert", "recipes", "automation", "activity", "compare", "library", "assistant", "performance"] {
                #expect(book.article(HelpCatalog.workspaceTopic(section)) != nil)
            }
            for pane in SettingsPane.allCases { #expect(book.article(HelpCatalog.settingsTopic(pane)) != nil) }
        }
    }

    @Test func routingRejectsExternalAndUnknownDestinations() throws {
        let book = try HelpCatalog.load("es")
        for raw in ["https://glossary", "file:///glossary", "metatron-help://user:secret@glossary", "metatron-help://glossary/path", "metatron-help://glossary?query=1", "metatron-help://glossary:123"] {
            #expect(HelpDestination(url: try #require(URL(string: raw))) == nil)
        }
        #expect(!book.contains(HelpDestination("absent")))
        #expect(!book.contains(HelpDestination("glossary", anchor: "absent")))
        let selection = HelpSelection()
        selection.query = "CSV"
        selection.navigate(HelpDestination("absent"), in: book)
        #expect(selection.query == "CSV")
        selection.navigate(HelpDestination("glossary", anchor: "markdown"), in: book)
        #expect(selection.destination == HelpDestination("glossary", anchor: "markdown"))
        #expect(selection.query.isEmpty)
    }

    @Test func searchUsesBodyAndLanguageFallbackIsExplicit() throws {
        let es = try HelpCatalog.load("es"), en = try HelpCatalog.load("en")
        #expect(es.article("audio")?.matches("modelo local") == true)
        #expect(en.article("saving")?.matches("JSON receipt") == true)
        #expect(es.article("compare")?.matches("   ") == true)
        #expect(es.article("compare")?.matches("xyz-no-such-topic") == false)
        #expect(HelpCatalog.language(for: .es) == "es")
        #expect(HelpCatalog.language(for: .en) == "en")
        #expect(HelpCatalog.language(for: .fr) == "en")
    }

    @Test(.timeLimit(.minutes(1))) func firstResultGuideRunsTheBundledCSVThroughTheRealWorkspace() async throws {
        let previousLanguage = SettingsStore.shared.language
        defer { SettingsStore.shared.language = previousLanguage }
        for language in [AppLanguage.es, .en] {
            SettingsStore.shared.language = language
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent("metatron-help-demo-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: folder) }
            let csv = folder.appendingPathComponent("demostracion.csv")
            let bytes = try HelpCatalog.demoCSV()
            #expect(String(decoding: bytes, as: UTF8.self) == "curso,estudiantes\nFisica,24\nQuimica,18\n")
            try bytes.write(to: csv)
            let store = WorkspaceStore(directory: folder.appendingPathComponent("Perfil"))
            store.addFiles([csv])
            var recipe = try #require(store.recipes.first { $0.name == "Documento a Markdown" })
            recipe.outputLocation = .nextToOriginal
            recipe.writeReceipt = true
            store.updateRecipe(recipe)
            store.selectedRecipeID = recipe.id
            #expect(store.conversionRecipe?.id == recipe.id)
            let simulation = try await Simulation.inspect(inputs: store.files, recipe: recipe)
            #expect(!simulation.isEmpty)
            #expect(!FileManager.default.fileExists(atPath: folder.appendingPathComponent("demostracion-metatron.md").path))
            let outputs = try await store.runRecipe(inputs: store.files, recipe: recipe)
            let markdown = try #require(outputs.first { $0.url.pathExtension == "md" })
            #expect(markdown.url.lastPathComponent == "demostracion-metatron.md")
            let text = try String(contentsOf: markdown.url, encoding: .utf8)
            for value in ["curso", "estudiantes", "Fisica", "24", "Quimica", "18"] { #expect(text.contains(value)) }
            #expect(try Data(contentsOf: csv) == bytes)
            #expect(outputs.contains { $0.url.lastPathComponent.hasPrefix("metatron-") && $0.url.pathExtension == "json" })
            #expect(store.jobs.first?.state == .completed)
        }
    }
}
