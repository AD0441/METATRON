import Foundation
import MetatronCore
import MetatronWorkflow
import Testing
@testable import Metatron

@MainActor struct SpreadsheetSettingsTests {
    @Test func externalDocumentEnginesKeepTheirOwnDefaultWithoutIgnoringAnExplicitChoice() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = WorkspaceStore(directory: root)
        var recipe = Recipe(name: "External", steps: [.init(action: "documentAdvanced", text: "markitdown")])
        #expect(store.configuredRecipe(recipe).conversionOptions?.spreadsheetSelection == nil)
        var options = ConversionOptions(); options.spreadsheetSelection = .active
        recipe.conversionOptions = options
        #expect(store.configuredRecipe(recipe).conversionOptions?.spreadsheetSelection == .active)
    }
    @Test func recipesInheritTheDefaultAndKeepAnExplicitSelection() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = WorkspaceStore(directory: root)
        var recipe = Recipe(name: "Excel", steps: [.init(action: "convert.csv")])
        #expect(store.configuredRecipe(recipe).conversionOptions?.spreadsheetSelection == SettingsStore.shared.spreadsheetSelection)
        var options = ConversionOptions(); options.spreadsheetSelection = .named("Detalle ñ")
        recipe.conversionOptions = options
        #expect(store.configuredRecipe(recipe).conversionOptions?.spreadsheetSelection == .named("Detalle ñ"))
        #expect(SettingsStore.shared.conversionOptions.spreadsheetSelection == SettingsStore.shared.spreadsheetSelection)
    }
}
