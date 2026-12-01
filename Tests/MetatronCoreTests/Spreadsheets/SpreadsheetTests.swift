import Foundation
import Testing
@testable import MetatronCore

struct SpreadsheetTests {
    private var fixture: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Fixtures/Spreadsheet/order-hidden-unicode.xlsx").standardizedFileURL
    }

    @Test func defaultUsesFirstVisibleSheetInWorkbookOrder() async throws {
        let rows = try await DataFiles.readXLSX(fixture)
        #expect(rows == [["value"], ["LOGICAL_FIRST_VISIBLE"]])
    }
    @Test(arguments: [SpreadsheetSelection.firstVisible, .active, .named("Detalle n\u{0303}"), .named("Oculta"), .all])
    func selectionResolvesLogicalOrderVisibilityAndUnicode(_ selection: SpreadsheetSelection) async throws {
        let before = try Data(contentsOf: fixture)
        let result = try await Spreadsheets.read(fixture, selection: selection)
        let expected: [String] = switch selection {
        case .firstVisible, .named("Detalle n\u{0303}"): ["Detalle ñ"]
        case .active: ["Resumen"]
        case .named: ["Oculta"]
        case .all: ["Oculta", "Detalle ñ", "Resumen"]
        }
        #expect(result.tables.map { $0.sheet.name } == expected)
        #expect(result.sheetCount == 3)
        #expect(result.warnings.contains { $0.contains("\(expected.count) de 3") })
        #expect(try Data(contentsOf: fixture) == before)
    }

    @Test func inspectingListsLogicalOrderWithoutReadingCells() async throws {
        let sheets = try await Spreadsheets.inspect(fixture)
        #expect(sheets.map(\.name) == ["Oculta", "Detalle ñ", "Resumen"])
        #expect(sheets.map(\.isHidden) == [true, false, false])
    }

    @Test(arguments: ["", "Missing", "detalle ñ"])
    func missingOrInexactNamesFailClearly(_ name: String) async {
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(fixture, selection: .named(name)) }
    }

    @Test(arguments: ["0", "99", "-1"])
    func unavailableActiveSheetIsNotSilentlySubstituted(_ active: String) async throws {
        let file = try await modified(["xl/workbook.xml": { $0.replacingOccurrences(of: "activeTab=\"2\"", with: "activeTab=\"" + active + "\"") }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file, selection: .active) }
    }

    @Test(arguments: ["https://example.invalid/worksheet.xml", "../../../outside.xml", "%2e%2e/%2e%2e/outside.xml", "worksheets/missing.xml"])
    func invalidRelationshipTargetsNeverFallBackToPhysicalFiles(_ target: String) async throws {
        let file = try await modified(["xl/_rels/workbook.xml.rels": { $0.replacingOccurrences(of: "Target=\"worksheets/sheet2.xml\"", with: "Target=\"" + target + "\"") }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    @Test func externalRelationshipIsRejected() async throws {
        let file = try await modified(["xl/_rels/workbook.xml.rels": { $0.replacingOccurrences(of: "Id=\"detail\"", with: "Id=\"detail\" TargetMode=\"External\"") }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    @Test(arguments: ["xl/workbook.xml", "xl/_rels/workbook.xml.rels", "xl/worksheets/sheet2.xml"])
    func malformedXMLIsNotPublishedAsAPartialTable(_ part: String) async throws {
        let file = try await modified([part: { String($0.dropLast(12)) }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    @Test func chartTabsDoNotShiftTheActiveIndex() async throws {
        let file = try await modified(["xl/_rels/workbook.xml.rels": { $0.replacingOccurrences(of: "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet3.xml\"", with: "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/chartsheet\" Target=\"worksheets/sheet3.xml\"") }])
        defer { clean(file) }
        #expect(try await Spreadsheets.read(file, selection: .active).tables.first?.sheet.name == "Resumen")
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file, selection: .all) }
    }

    @Test func sparseCoordinatesCannotAllocateAnUnboundedMatrix() async throws {
        let file = try await modified(["xl/worksheets/sheet2.xml": { $0.replacingOccurrences(of: "row r=\"2\"", with: "row r=\"1048576\"") }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    @Test(arguments: ["0", "-9223372036854775808"])
    func invalidRowCoordinatesThrowInsteadOfTrapping(_ row: String) async throws {
        let file = try await modified(["xl/worksheets/sheet2.xml": { $0.replacingOccurrences(of: "row r=\"2\"", with: "row r=\"" + row + "\"") }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    @Test func legacyOptionsDecodeWithoutTheNewField() throws {
        let encoded = try JSONEncoder().encode(ConversionOptions())
        var object = try #require(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object.removeValue(forKey: "spreadsheetSelection")
        let legacy = try JSONDecoder().decode(ConversionOptions.self, from: JSONSerialization.data(withJSONObject: object))
        #expect(legacy.spreadsheetSelection == nil)
    }

    @Test(arguments: [SpreadsheetSelection.firstVisible, .active, .named("Detalle ñ"), .all])
    func selectionRoundTripsInOptions(_ selection: SpreadsheetSelection) throws {
        var options = ConversionOptions()
        options.spreadsheetSelection = selection
        #expect(try JSONDecoder().decode(ConversionOptions.self, from: JSONEncoder().encode(options)) == options)
    }


    @Test func sharedStringsAndCachedFormulaUseTheirDeclaredParts() async throws {
        let worksheet = "<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData><row r=\"1\"><c r=\"A1\" t=\"s\"><v>0</v></c></row><row r=\"2\"><c r=\"A2\" t=\"s\"><v>1</v></c></row><row r=\"3\"><c r=\"A3\"><f>2+2</f><v>4</v></c></row></sheetData></worksheet>"
        let strings = "<s:sst xmlns:s=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><s:si><s:t>value</s:t></s:si><s:si><s:r><s:t>hola </s:t></s:r><s:rPh><s:t>phonetic</s:t></s:rPh><s:r><s:t>mundo</s:t></s:r></s:si></s:sst>"
        let file = try await modified([
            "xl/_rels/workbook.xml.rels": { $0.replacingOccurrences(of: "</Relationships>", with: "<Relationship Id=\"strings\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings\" Target=\"strings/cadenas.xml\"/></Relationships>") },
            "xl/strings/cadenas.xml": { _ in strings }, "xl/worksheets/sheet2.xml": { _ in worksheet }
        ])
        defer { clean(file) }
        #expect(try await DataFiles.readXLSX(file) == [["value"], ["hola mundo"], ["4"]])
    }

    @Test func unresolvedSharedStringIsAnErrorInsteadOfItsNumericIndex() async throws {
        let file = try await modified(["xl/worksheets/sheet2.xml": { $0.replacingOccurrences(of: "t=\"inlineStr\"><is><t>LOGICAL_FIRST_VISIBLE</t></is>", with: "t=\"s\"><v>999</v>") }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    @Test func extensionElementsNamedSheetCannotAlterTheWorkbookList() async throws {
        let file = try await modified(["xl/workbook.xml": { $0.replacingOccurrences(of: "</x:workbook>", with: "<x:extLst><extra:sheet xmlns:extra=\"urn:extension\" name=\"Not a worksheet\"/></x:extLst></x:workbook>") }])
        defer { clean(file) }
        #expect(try await Spreadsheets.inspect(file).map(\.name) == ["Oculta", "Detalle ñ", "Resumen"])
    }

    @Test func percentEncodedUnicodePartIsResolvedInsideThePackage() async throws {
        let xml = "<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData><row r=\"1\"><c r=\"A1\" t=\"inlineStr\"><is><t>Unicode part</t></is></c></row></sheetData></worksheet>"
        let file = try await modified([
            "xl/_rels/workbook.xml.rels": { $0.replacingOccurrences(of: "worksheets/sheet2.xml", with: "worksheets/Hoja%20%C3%B1.xml") },
            "xl/worksheets/Hoja ñ.xml": { _ in xml }
        ])
        defer { clean(file) }
        #expect(try await DataFiles.readXLSX(file) == [["Unicode part"]])
    }

    @Test func sanitizedSheetNamesCannotCollideOrEscapeTheDestination() async throws {
        let file = try await modified(["xl/workbook.xml": { $0.replacingOccurrences(of: "Oculta", with: "A/B").replacingOccurrences(of: "Detalle ñ", with: "A:B") }])
        defer { clean(file) }
        let output = file.deletingLastPathComponent().appendingPathComponent("output")
        var options = ConversionOptions(); options.spreadsheetSelection = .all
        let result = try await Engine(options: options, planner: OutputPlanner(location: .folder(output))).run(.convert(.csv), on: [file])
        #expect(result.outputs.count == 3)
        #expect(Set(result.outputs.map(\.lastPathComponent)).count == 3)
        #expect(result.outputs.allSatisfy { $0.deletingLastPathComponent().standardizedFileURL == output.standardizedFileURL })
        #expect(result.outputs[0].lastPathComponent.contains("1 A-B"))
        #expect(result.outputs[1].lastPathComponent.contains("2 A-B"))
    }

    @Test(arguments: [OutputFormat.csv, .json, .md, .pdf])
    func emptySheetsKeepTheirIdentitiesInAllSheetExport(_ format: OutputFormat) async throws {
        let file = try await modified(["xl/worksheets/sheet3.xml": { _ in "<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData/></worksheet>" }])
        defer { clean(file) }
        var options = ConversionOptions(); options.spreadsheetSelection = .all
        let result = try await Engine(options: options, planner: OutputPlanner(location: .folder(file.deletingLastPathComponent().appendingPathComponent("output")))).run(.convert(format), on: [file])
        #expect(result.outputs.count == 3)
        #expect(result.warnings.contains { $0.contains("sin celdas") })
        #expect(result.outputs[0].lastPathComponent.contains("Oculta"))
        #expect(try Data(contentsOf: result.outputs[0]).isEmpty == false)
    }

    @Test(arguments: ["xl/workbook.xml", "xl/_rels/workbook.xml.rels", "xl/worksheets/sheet2.xml"])
    func wrongRootIsNotTreatedAsAnEmptySheet(_ part: String) async throws {
        let file = try await modified([part: { "<wrong xmlns=\"urn:wrong\">" + $0 + "</wrong>" }])
        defer { clean(file) }
        await #expect(throws: MetatronError.self) { try await Spreadsheets.read(file) }
    }

    private func modified(_ changes: [String: (String) -> String]) async throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("metatron-book-test-" + UUID().uuidString)
        let package = root.appendingPathComponent("package")
        do {
            try await Archives.extract(fixture, into: package)
            for (part, transform) in changes {
                let path = package.appendingPathComponent(part)
                let previous = FileManager.default.fileExists(atPath: path.path) ? try String(contentsOf: path, encoding: .utf8) : ""
                try FileManager.default.createDirectory(at: path.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data(transform(previous).utf8).write(to: path)
            }
            let output = root.appendingPathComponent("modified.xlsx")
            let items = try FileManager.default.contentsOfDirectory(at: package, includingPropertiesForKeys: nil)
            try await Archives.zip(items, to: output)
            return output
        } catch { try? FileManager.default.removeItem(at: root); throw error }
    }
    private func clean(_ file: URL) { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }

}
