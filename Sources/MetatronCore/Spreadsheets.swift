import Foundation

public enum SpreadsheetSelection: Codable, Hashable, Sendable {
    case firstVisible, active, named(String), all

    public var mode: String {
        switch self { case .firstVisible: "first-visible"; case .active: "active"; case .named: "named"; case .all: "all" }
    }
    public var title: String {
        switch self {
        case .firstVisible: "Primera hoja visible"
        case .active: "Hoja activa"
        case .named(let name): "Hoja: " + name
        case .all: "Todas las hojas (incluidas ocultas)"
        }
    }
    public static let lossWarning = "Excel: se exportan valores guardados, sin recalcular fórmulas ni conservar estilos o gráficos. Fechas y formatos numéricos pueden aparecer como valores internos; las fórmulas sin resultado guardado quedan vacías."
}

public struct SpreadsheetSheet: Codable, Hashable, Sendable {
    public let name: String
    public let state: String
    public let isWorksheet: Bool
    public var isHidden: Bool { state != "visible" }
    let relationship: String
}

public struct SpreadsheetTable: Sendable {
    public let sheet: SpreadsheetSheet
    public let rows: DataFiles.Table
}

public struct SpreadsheetReadResult: Sendable {
    public let tables: [SpreadsheetTable]
    public let sheetCount: Int
    public let sourceName: String
    public var warnings: [String] {
        let names = tables.prefix(8).map { "«" + $0.sheet.name + "»" }.joined(separator: ", ")
        let more = tables.count > 8 ? " y \(tables.count - 8) más" : ""
        let hidden = tables.filter { $0.sheet.isHidden }.count
        var result = ["\(sourceName): \(tables.count) de \(sheetCount) hojas exportadas: \(names)\(more).", SpreadsheetSelection.lossWarning]
        if hidden > 0 { result.append("La selección incluye \(hidden) hoja(s) oculta(s).") }
        if tables.contains(where: { $0.rows.isEmpty }) { result.append("Hay hojas sin celdas con valor guardado; sus salidas se identifican como vacías.") }
        return result
    }
}

/// Resolves the workbook and its relationships; physical worksheet filenames never set the order.
public enum Spreadsheets {
    public static func inspect(_ url: URL, selection: SpreadsheetSelection? = nil) async throws -> [SpreadsheetSheet] {
        let folder = try Archives.temporaryFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        try await Archives.extract(url, into: folder)
        let package = try WorkbookPackage(root: folder)
        return try selection.map { try package.select($0) } ?? package.sheets
    }

    public static func read(_ url: URL, selection: SpreadsheetSelection = .firstVisible) async throws -> SpreadsheetReadResult {
        if case .named(let name) = selection, name.isEmpty { throw MetatronError.badData("Escribe el nombre exacto de la hoja de Excel.") }
        try Task.checkCancellation()
        let folder = try Archives.temporaryFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        try await Archives.extract(url, into: folder)
        let package = try WorkbookPackage(root: folder)
        let selected = try package.select(selection)
        var shared: [String] = []
        let stringParts = package.relationships.values.filter { $0.kind == "sharedStrings" }
        guard stringParts.count <= 1 else { throw MetatronError.badData("El libro repite su tabla de cadenas compartidas.") }
        if let relationship = stringParts.first { shared = try SharedStringsParser.parse(Data(contentsOf: package.resolve(relationship))) }
        var tables: [SpreadsheetTable] = []
        var remainingCells = 1_000_000
        for sheet in selected {
            try Task.checkCancellation()
            guard sheet.isWorksheet, let relationship = package.relationships[sheet.relationship] else {
                throw MetatronError.badData("«\(sheet.name)» no es una hoja de celdas compatible. Selecciona otra hoja.")
            }
            let rows = try SheetParser.parse(Data(contentsOf: package.resolve(relationship)), shared: shared, cellBudget: remainingCells)
            remainingCells -= rows.reduce(0) { $0 + $1.count }
            tables.append(SpreadsheetTable(sheet: sheet, rows: rows))
        }
        return SpreadsheetReadResult(tables: tables, sheetCount: package.sheets.count, sourceName: url.lastPathComponent)
    }

    public static func safeSheetName(_ name: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:*?\"<>|").union(.controlCharacters)
        let cleaned = name.unicodeScalars.map { forbidden.contains($0) ? "-" : String($0) }.joined()
            .trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ".")))
        var limited = String(cleaned.prefix(80))
        while limited.utf8.count > 80 { limited.removeLast() }
        return limited.isEmpty ? "Hoja" : limited
    }
}

private struct WorkbookRelationship {
    let target: String
    let kind: String
    let external: Bool
}

private struct WorkbookPackage {
    let root: URL
    let workbook: URL
    let relationships: [String: WorkbookRelationship]
    let sheets: [SpreadsheetSheet]
    let activeTab: Int

    init(root: URL) throws {
        self.root = root.resolvingSymlinksInPath().standardizedFileURL
        let packageRelationships = RelationshipsXML()
        try parseXML(Self.part("_rels/.rels", relativeTo: self.root, root: self.root), delegate: packageRelationships)
        let books = packageRelationships.items.values.filter { $0.kind == "officeDocument" }
        guard books.count == 1, let book = books.first, !book.external else { throw MetatronError.badData("El XLSX no define un libro interno válido.") }
        workbook = try Self.part(book.target, relativeTo: self.root, root: self.root)
        let links = RelationshipsXML()
        let relsName = (workbook.lastPathComponent + ".rels").addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        let relsURL = try Self.part("_rels/" + relsName, relativeTo: workbook.deletingLastPathComponent(), root: self.root)
        try parseXML(relsURL, delegate: links)
        relationships = links.items
        let metadata = WorkbookXML()
        try parseXML(workbook, delegate: metadata)
        guard !metadata.items.isEmpty else { throw MetatronError.badData("El libro no contiene hojas.") }
        activeTab = metadata.activeTab
        sheets = try metadata.items.map { item in
            guard let link = links.items[item.relationship] else { throw MetatronError.badData("Falta la relación de la hoja «\(item.name)».") }
            return SpreadsheetSheet(name: item.name, state: item.state, isWorksheet: link.kind == "worksheet", relationship: item.relationship)
        }
    }

    func select(_ selection: SpreadsheetSelection) throws -> [SpreadsheetSheet] {
        switch selection {
        case .firstVisible:
            guard let sheet = sheets.first(where: { !$0.isHidden && $0.isWorksheet }) else { throw MetatronError.badData("El libro no contiene hojas de celdas visibles.") }
            return [sheet]
        case .active:
            guard sheets.indices.contains(activeTab), !sheets[activeTab].isHidden, sheets[activeTab].isWorksheet else {
                throw MetatronError.badData("La hoja activa no está disponible o está oculta. Elige una hoja por nombre o la primera visible.")
            }
            return [sheets[activeTab]]
        case .named(let name):
            let matches = sheets.filter { $0.name == name }
            guard matches.count == 1 else { throw MetatronError.badData("No hay una hoja única con el nombre exacto «\(name)».") }
            guard matches[0].isWorksheet else { throw MetatronError.badData("«\(name)» no es una hoja de celdas compatible.") }
            return matches
        case .all:
            guard sheets.allSatisfy(\.isWorksheet) else { throw MetatronError.badData("El libro incluye pestañas no tabulares. Selecciona una hoja de celdas por nombre.") }
            return sheets
        }
    }

    func resolve(_ relationship: WorkbookRelationship) throws -> URL {
        guard !relationship.external else { throw MetatronError.badData("No se leen hojas ni cadenas de Excel desde relaciones externas.") }
        return try Self.part(relationship.target, relativeTo: workbook.deletingLastPathComponent(), root: root)
    }

    static func part(_ target: String, relativeTo directory: URL, root: URL) throws -> URL {
        guard let components = URLComponents(string: target), components.scheme == nil, components.host == nil,
              components.query == nil, components.fragment == nil,
              let path = components.percentEncodedPath.removingPercentEncoding, !path.isEmpty, !path.contains("\0"), !path.contains("\\") else {
            throw MetatronError.badData("La relación de Excel no contiene una ruta interna válida.")
        }
        let candidate = (path.hasPrefix("/") ? root.appendingPathComponent(String(path.dropFirst())) : directory.appendingPathComponent(path))
            .standardizedFileURL.resolvingSymlinksInPath()
        guard candidate.path.hasPrefix(root.path + "/"),
              (try? candidate.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true else {
            throw MetatronError.badData("Falta una parte del XLSX o su relación sale del paquete.")
        }
        return candidate
    }
}

private func parseXML(_ url: URL, delegate: PackageXML) throws {
    try Task.checkCancellation()
    guard let stream = InputStream(url: url) else { throw MetatronError.unreadable(url) }
    let parser = XMLParser(stream: stream)
    parser.shouldProcessNamespaces = true
    parser.shouldReportNamespacePrefixes = true
    parser.shouldResolveExternalEntities = false
    parser.delegate = delegate
    let parsed = parser.parse()
    try Task.checkCancellation()
    guard parsed, delegate.validRoot, delegate.problem == nil else { throw MetatronError.badData(delegate.problem ?? "XML de Excel incompleto o no compatible: " + url.lastPathComponent) }
}

private class PackageXML: NSObject, XMLParserDelegate {
    var validRoot = false
    private var sawRoot = false
    var namespaces: [String: [String]] = [:]
    var path: [String] = []
    var problem: String?
    func root(_ name: String, namespace: String?, expected: String, allowed: [String]) {
        guard !sawRoot else { return }
        sawRoot = true; validRoot = name == expected && allowed.contains(namespace ?? "")
    }
    func parser(_ parser: XMLParser, didStartMappingPrefix prefix: String, toURI namespaceURI: String) { namespaces[prefix, default: []].append(namespaceURI) }
    func parser(_ parser: XMLParser, didEndMappingPrefix prefix: String) { _ = namespaces[prefix]?.popLast() }
    func reject(_ parser: XMLParser, _ message: String) { problem = message; parser.abortParsing() }
    func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String]) {
        path.append(name)
        if Task.isCancelled { parser.abortParsing() }
    }
    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) { _ = path.popLast() }
}

private final class RelationshipsXML: PackageXML {
    var items: [String: WorkbookRelationship] = [:]
    override func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
        super.parser(parser, didStartElement: name, namespaceURI: namespaceURI, qualifiedName: qualifiedName, attributes: a)
        root(name, namespace: namespaceURI, expected: "Relationships", allowed: ["http://schemas.openxmlformats.org/package/2006/relationships"])
        guard path == ["Relationships", "Relationship"], namespaceURI == "http://schemas.openxmlformats.org/package/2006/relationships" else { return }
        guard let id = a["Id"], !id.isEmpty, let target = a["Target"], let type = a["Type"], items[id] == nil else {
            reject(parser, "Las relaciones de Excel están incompletas o repiten identificadores."); return
        }
        let allowed = ["http://schemas.openxmlformats.org/officeDocument/2006/relationships/", "http://purl.oclc.org/ooxml/officeDocument/relationships/"]
        let kind = allowed.first(where: { type.hasPrefix($0) }).map { String(type.dropFirst($0.count)) } ?? "unsupported"
        items[id] = WorkbookRelationship(target: target, kind: kind, external: (a["TargetMode"] ?? "Internal") != "Internal")
    }
}

private final class WorkbookXML: PackageXML {
    struct Sheet { let name: String; let state: String; let relationship: String }
    var items: [Sheet] = []
    var activeTab = 0
    private var hasView = false
    override func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
        super.parser(parser, didStartElement: name, namespaceURI: namespaceURI, qualifiedName: qualifiedName, attributes: a)
        root(name, namespace: namespaceURI, expected: "workbook", allowed: ["http://schemas.openxmlformats.org/spreadsheetml/2006/main", "http://purl.oclc.org/ooxml/spreadsheetml/main"])
        guard ["http://schemas.openxmlformats.org/spreadsheetml/2006/main", "http://purl.oclc.org/ooxml/spreadsheetml/main"].contains(namespaceURI ?? "") else { return }
        if path == ["workbook", "bookViews", "workbookView"], !hasView { activeTab = Int(a["activeTab"] ?? "0") ?? -1; hasView = true }
        guard path == ["workbook", "sheets", "sheet"] else { return }
        let ids = a.filter { attribute in
            let key = attribute.key.split(separator: ":", maxSplits: 1)
            guard key.count == 2, key[1] == "id" else { return false }
            return ["http://schemas.openxmlformats.org/officeDocument/2006/relationships", "http://purl.oclc.org/ooxml/officeDocument/relationships"].contains(namespaces[String(key[0])]?.last ?? "")
        }
        guard let title = a["name"], !title.isEmpty, ids.count == 1,
              let id = ids.first?.value, !id.isEmpty else {
            reject(parser, "Hay una hoja de Excel sin nombre o sin relación."); return
        }
        let state = a["state"] ?? "visible"
        guard ["visible", "hidden", "veryHidden"].contains(state) else { reject(parser, "Estado de visibilidad de Excel no válido."); return }
        items.append(Sheet(name: title, state: state, relationship: id))
    }
}
