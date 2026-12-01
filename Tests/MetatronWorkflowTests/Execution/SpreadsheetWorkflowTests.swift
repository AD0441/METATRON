import Foundation
import MetatronCore
import MetatronWorkflow
import Testing

struct SpreadsheetWorkflowTests {
    private var workbook: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Fixtures/Spreadsheet/order-hidden-unicode.xlsx").standardizedFileURL
    }
    private func recipe(selection: SpreadsheetSelection, directory: URL, steps: [RecipeStep] = [.init(action: "convert.csv")]) -> Recipe {
        var recipe = Recipe(name: "Excel", steps: steps, folderPath: directory.path)
        var options = ConversionOptions(); options.spreadsheetSelection = selection
        recipe.conversionOptions = options; recipe.writeReceipt = false
        return recipe
    }
    @Test(arguments: [OutputFormat.csv, .tsv, .json, .md, .html, .pdf])
    func allSheetsProduceIdentifiableFilesAndWarnings(_ format: OutputFormat) async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let original = try FileIntegrity.digest(workbook)
        let recipe = recipe(selection: .all, directory: fixture.directory, steps: [.init(action: "convert." + format.rawValue)])
        let result = try await RecipeExecutor.execute(inputs: [workbook], recipe: recipe)
        #expect(result.files.count == 3)
        for name in ["Oculta", "Detalle ñ", "Resumen"] { #expect(result.files.contains { $0.url.lastPathComponent.contains(name) }) }
        #expect(result.warnings.contains { $0.contains("3 de 3") })
        #expect(result.warnings.contains { $0.contains("oculta") })
        #expect(result.warnings.contains { $0.contains("sin recalcular") })
        #expect(try FileIntegrity.digest(workbook) == original)
        for file in result.files { try FileIntegrity.validate(file.url) }
    }
    @Test func allSheetNamesSurviveAChainAndRepeatedRuns() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let recipe = recipe(selection: .all, directory: fixture.directory, steps: [.init(action: "convert.csv"), .init(action: "convert.json")])
        let first = try await RecipeExecutor.execute(inputs: [workbook], recipe: recipe)
        let second = try await RecipeExecutor.execute(inputs: [workbook], recipe: recipe)
        #expect(Set((first.files + second.files).map(\.url)).count == 6)
        #expect(first.files.allSatisfy { $0.url.pathExtension == "json" })
        #expect(first.files.contains { $0.url.lastPathComponent.contains("Detalle ñ") })
        #expect(try FileIntegrity.digest(first.files[0].url) == first.files[0].digest)
    }
    @Test func unknownNamedSheetDoesNotCreatePublishedFiles() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let output = fixture.directory.appendingPathComponent("not-published")
        await #expect(throws: MetatronError.self) {
            try await RecipeExecutor.execute(inputs: [workbook], recipe: recipe(selection: .named("Missing"), directory: output))
        }
        #expect(!FileManager.default.fileExists(atPath: output.path))
    }
    @Test func cancellationBeforePublishingAllSheetsLeavesNoPartialFiles() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let original = try FileIntegrity.digest(workbook)
        let configured = recipe(selection: .all, directory: fixture.directory.appendingPathComponent("output"))
        let task = Task {
            try await RecipeExecutor.execute(inputs: [workbook], recipe: configured) { message in
                if message == "Verificando y publicando" { withUnsafeCurrentTask { $0?.cancel() } }
            }
        }
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect((try? FileManager.default.contentsOfDirectory(atPath: configured.folderPath!))?.isEmpty ?? true)
        #expect(try FileIntegrity.digest(workbook) == original)
    }
    @Test func simulationResolvesNamesWithoutPublishing() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let configured = recipe(selection: .all, directory: fixture.directory.appendingPathComponent("output"))
        let rows = try await Simulation.inspect(inputs: [workbook], recipe: configured)
        #expect(rows.first?.facts.contains { $0.contains("Oculta, Detalle ñ, Resumen") } == true)
        #expect(rows.first?.warnings.contains { $0.contains("ocultas") } == true)
        #expect(!FileManager.default.fileExists(atPath: configured.folderPath!))
    }
    @Test func nativeStructuredMarkdownUsesTheSavedSheetChoice() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let configured = recipe(selection: .named("Detalle ñ"), directory: fixture.directory.appendingPathComponent("output"), steps: [.init(action: "documentAdvanced", text: "native")])
        let result = try await RecipeExecutor.execute(inputs: [workbook], recipe: configured)
        let markdown = try #require(result.files.first).url.appendingPathComponent("documento.md")
        let text = try String(contentsOf: markdown, encoding: .utf8)
        #expect(text.contains("Detalle ñ"))
        #expect(text.contains("LOGICAL\\_FIRST\\_VISIBLE"))
        #expect(!text.contains("PHYSICAL\\_FIRST"))
    }
    @Test func externalEngineDoesNotSilentlyIgnoreAnExplicitSheetSelection() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        await #expect(throws: WorkflowError.self) {
            try await DocumentProcessing.structured(workbook, engine: .markitdown, into: fixture.directory.appendingPathComponent("output"), spreadsheetSelection: .active)
        }
    }
    @Test func recipeRoundTripPreservesTheSelection() throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let value = recipe(selection: .named("Detalle ñ"), directory: fixture.directory)
        #expect(try JSONDecoder().decode(Recipe.self, from: JSONEncoder().encode(value)) == value)
    }
}
