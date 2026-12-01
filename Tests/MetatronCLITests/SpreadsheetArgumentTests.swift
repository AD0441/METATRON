import MetatronCore
import MetatronWorkflow
import Testing
@testable import MetatronCLI

struct SpreadsheetArgumentTests {
    @Test(arguments: ["first-visible", "active", "all"])
    func modeIsSeparatedFromPathsAndOtherOptions(_ mode: String) throws {
        let (args, selection) = try MetatronCommand.parseSpreadsheetSelection(["run", "/tmp/Libro ñ.xlsx", "--recipe", "saved.json", "--sheets", mode, "--json"])
        #expect(args == ["run", "/tmp/Libro ñ.xlsx", "--recipe", "saved.json", "--json"])
        #expect(selection?.mode == mode)
    }
    @Test(arguments: ["Detalle ñ", "--json", "--sheets", "スペイン"])
    func sheetNameIsAValueEvenWhenItLooksLikeAFlag(_ name: String) throws {
        let (args, selection) = try MetatronCommand.parseSpreadsheetSelection(["convert", "book.xlsx", "--sheet", name, "--to", "csv"])
        #expect(selection == .named(name))
        #expect(args == ["convert", "book.xlsx", "--to", "csv"])
    }
    @Test(arguments: [["--sheet"], ["--sheets"], ["--sheets", "unknown"], ["--sheets", "all", "--sheet", "Resumen"], ["--sheet", "A", "--sheet", "B"]])
    func invalidOrConflictingSelectorsAreRejected(_ tail: [String]) {
        #expect(throws: WorkflowError.self) { try MetatronCommand.parseSpreadsheetSelection(["convert", "book.xlsx"] + tail) }
    }
    @Test func unrelatedOptionValuesAreNotInterpretedAsSelectors() throws {
        let input = ["run", "book.xlsx", "--recipe", "--sheets", "--json"]
        let (args, selection) = try MetatronCommand.parseSpreadsheetSelection(input)
        #expect(args == input)
        #expect(selection == nil)
    }
    @Test func unrelatedCommandsKeepTheirArguments() throws {
        let input = ["assist", "--sheets", "all"]
        let (args, selection) = try MetatronCommand.parseSpreadsheetSelection(input)
        #expect(args == input)
        #expect(selection == nil)
    }
}
