import Foundation
import Darwin
import CoreGraphics
import FoundationModels
import MetatronCore
import MetatronWorkflow

@main struct MetatronCommand {
    static func main() async {
        let operation = Task { try await run() }
        let signals = [SIGINT, SIGTERM].map { number in
            signal(number, SIG_IGN)
            let source = DispatchSource.makeSignalSource(signal: number, queue: .global())
            source.setEventHandler { @Sendable in operation.cancel() }; source.resume(); return source
        }
        defer { signals.forEach { $0.cancel() } }
        do { try await operation.value }
        catch is CancellationError { FileHandle.standardError.write(Data("Cancelado. Los originales se conservan.\n".utf8)); exit(130) }
        catch { FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8)); exit(1) }
    }
    private static func run() async throws {
        let rawArgs = Array(CommandLine.arguments.dropFirst())
        let (args, sheetSelection) = try parseSpreadsheetSelection(rawArgs)
        guard let command = args.first, command != "help" else { help(); return }
        func option(_ flag: String) -> String? { args.firstIndex(of: flag).flatMap { $0 + 1 < args.count ? args[$0 + 1] : nil } }
        if command == "sheets" {
            guard args.count > 1 else { throw WorkflowError.invalid("Usa sheets archivo.xlsx [--json].") }
            let sheets = try await Spreadsheets.inspect(URL(fileURLWithPath: args[1]))
            if args.contains("--json") { print(String(decoding: try JSONEncoder().encode(sheets), as: UTF8.self)) }
            else { for sheet in sheets { print(sheet.name + "\t" + sheet.state + (sheet.isWorksheet ? "" : "\tno tabular")) } }
            return
        }
        if command == "speech-status" || command == "speech-install" {
            let locale = option("--locale") ?? "es-CL"
            if command == "speech-install" { try await AppleSpeech.installLanguage(locale) }
            let state = await AppleSpeech.languageStatus(locale)
            print(String(decoding: try JSONEncoder().encode(state), as: UTF8.self)); return
        }
        if command == "engines" {
            let engines = Engines.current
            print("Metal: \(HardwareProfile.current().deviceName)\nFFmpeg: \(engines.ffmpeg?.path ?? "no instalado")\nLibreOffice: \(engines.soffice?.path ?? "no instalado")\nGhostscript: \(engines.ghostscript?.path ?? "no instalado")\nWebP: \(engines.cwebp?.path ?? "no instalado")")
            return
        }
        if command == "run" || command == "goal" || command == "document" {
            let flags:Set<String>=["--recipe","--goal","--engine","--engine-path","--locale","--sheets","--sheet","-o"]
            var paths:[URL]=[];var index=1
            while index<args.count {
                if flags.contains(args[index]) {index += 2;continue}
                if args[index] == "--json" {index += 1;continue}
                paths.append(URL(fileURLWithPath:args[index]));index += 1
            }
            var recipe:Recipe
            if command == "run" {
                guard let file=option("--recipe") else {throw WorkflowError.invalid("Usa --recipe receta.metatron.json")}
                recipe=try JSONDecoder().decode(Recipe.self,from:Data(contentsOf:URL(fileURLWithPath:file)))
            } else if command == "document" {
                guard let engine=DocumentEngineID(rawValue:option("--engine") ?? "native") else {throw WorkflowError.invalid("Motor desconocido. Usa native, markitdown o docling.")}
                recipe=Recipe(name:"Documento para análisis",steps:[.init(action:"documentAdvanced",text:engine.rawValue)])
            } else {
                guard ["web","analysis"].contains(option("--goal") ?? "") else {throw WorkflowError.invalid("Elige --goal web o --goal analysis.")}
                let name=option("--goal") == "web" ? "Preparar para la web" : "Documento para análisis"
                guard let preset=Recipe.builtIns.first(where:{$0.name == name}) else {throw WorkflowError.emptyResult}
                recipe=preset
            }
            guard !paths.isEmpty else {throw WorkflowError.invalid("Añade uno o más archivos.")}
            if let output=option("-o") {recipe.folderPath=output}
            recipe.documentEnginePath=option("--engine-path") ?? recipe.documentEnginePath
            if let locale = option("--locale") { var options = recipe.conversionOptions ?? ConversionOptions(); options.speechLocale = locale; recipe.conversionOptions = options }
            if let sheetSelection { var options = recipe.conversionOptions ?? ConversionOptions(); options.spreadsheetSelection = sheetSelection; recipe.conversionOptions = options }
            let result=try await RecipeExecutor.execute(inputs:paths,recipe:recipe)
            printWarnings(result)
            if args.contains("--json") {
                let data=try JSONEncoder().encode(result.files);print(String(decoding:data,as:UTF8.self))
            } else {result.files.forEach {print($0.url.path)}}
            return
        }
        if command == "assist" {
            guard #available(macOS 26, *), SystemLanguageModel.default.availability == .available else { throw WorkflowError.invalid("El modelo local de Apple no está disponible.") }
            let prompt = args.dropFirst().joined(separator: " ")
            let session = LanguageModelSession(instructions: "Responde en español. Sugiere pasos breves de conversión de archivos. No ejecutes acciones ni comandos.")
            print(try await session.respond(to: String(prompt.prefix(6000)), options: GenerationOptions(maximumResponseTokens: 180)).content)
            return
        }
        if command == "benchmark" {
            let result = try await ImageBenchmark.run()
            let profile = HardwareProfile.current()
            let json: [String: Any] = ["device": profile.deviceName, "unifiedMemory": profile.unifiedMemory, "cpuMilliseconds": result.cpuSeconds * 1000, "metalMilliseconds": result.metalSeconds * 1000, "inputWidth": result.width, "inputHeight": result.height, "repetitions": 3]
            print(String(decoding: try JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted,.sortedKeys]), as: UTF8.self)); return
        }
        guard args.count > 1 else { help(); throw WorkflowError.invalid("Falta el archivo o carpeta de entrada.") }
        if command == "make-fixture" { try makeFixture(URL(fileURLWithPath: args[1], isDirectory: true)); return }
        if command == "formats" {
            let actions = ActionCatalog.convertActions(for: [URL(fileURLWithPath: args[1])]) + ActionCatalog.toolActions(for: [URL(fileURLWithPath: args[1])])
            actions.forEach { print($0.id) }; return
        }
        let sourceIndex = command == "tool" ? 2 : 1
        guard args.count > sourceIndex else { throw WorkflowError.invalid("Falta el archivo de entrada.") }
        let input = URL(fileURLWithPath: args[sourceIndex])
        let format = option("--to") ?? "jpg"
        let action: String
        switch command {
        case "transcribe":
            let selected = option("--to") ?? "txt"
            guard ["txt", "md"].contains(selected) else { throw WorkflowError.invalid("Transcribe usa --to txt o --to md.") }
            action = "convert." + selected
        case "research": action = "research"
        case "ocr": action = FileKind.of(input) == .pdf ? "tool.extractPDFText" : "tool.extractText"
        case "tool": action = args[1] == "resize" ? "resize" : "tool." + args[1]
        case "convert", "simulate", "watch": action = "convert." + format
        default: throw WorkflowError.invalid("Comando desconocido: \(command)")
        }
        var recipe = Recipe(name: "CLI", steps: [.init(action: action, number: Double(option("--size") ?? "1920") ?? 1920)], quality: Double(option("--quality") ?? "0.85") ?? 0.85, folderPath: option("-o"))
        if let locale = option("--locale") { var options = ConversionOptions(); options.speechLocale = locale; recipe.conversionOptions = options }
        if let sheetSelection { var options = recipe.conversionOptions ?? ConversionOptions(); options.spreadsheetSelection = sheetSelection; recipe.conversionOptions = options }
        if command == "simulate" { for row in try await Simulation.inspect(inputs: [input], recipe: recipe) { print(row.destination); row.facts.forEach { print("· " + $0) }; row.warnings.forEach { print("· " + $0) } }; return }
        if command == "watch" {
            if let output = recipe.folderPath,
               URL(fileURLWithPath: output).resolvingSymlinksInPath().standardizedFileURL == input.resolvingSymlinksInPath().standardizedFileURL {
                throw WorkflowError.invalid("La salida debe estar fuera de la carpeta vigilada para evitar ciclos.")
            }
            let (stream, continuation) = AsyncThrowingStream<URL, Error>.makeStream()
            let watcher = FolderWatcher(folder: input, onError: { continuation.finish(throwing: WorkflowError.invalid($0)) }) { continuation.yield($0) }
            guard watcher.start() else { throw WorkflowError.invalid("No se pudo vigilar la carpeta de entrada.") }
            defer { watcher.stop(); continuation.finish() }
            FileHandle.standardOutput.write(Data("Vigilando \(input.path). Ctrl+C para terminar.\n".utf8))
            for try await file in stream where FileKind.of(file) != .folder {
                guard RecipeCompatibility.issue(inputs: [file], recipe: recipe) == nil else { continue }
                do { let result = try await RecipeExecutor.execute(inputs: [file], recipe: recipe); printWarnings(result); result.files.forEach { print($0.url.path) } }
                catch is CancellationError { throw CancellationError() }
                catch { FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8)) }
            }
            try Task.checkCancellation()
            return
        }
        let result = try await RecipeExecutor.execute(inputs: [input], recipe: recipe)
        printWarnings(result)
        result.files.forEach { print($0.url.path) }
    }
    static func parseSpreadsheetSelection(_ args: [String]) throws -> ([String], SpreadsheetSelection?) {
        guard let command = args.first, ["convert", "run", "goal", "document", "simulate", "watch"].contains(command) else { return (args, nil) }
        var remaining = [command]
        var selected: SpreadsheetSelection?
        let otherValues: Set<String> = ["--to", "--quality", "--size", "--recipe", "--goal", "--engine", "--engine-path", "--locale", "-o"]
        var index = 1
        while index < args.count {
            let flag = args[index]
            if otherValues.contains(flag), index + 1 < args.count {
                remaining += [flag, args[index + 1]]; index += 2; continue
            }
            guard flag == "--sheets" || flag == "--sheet" else { remaining.append(flag); index += 1; continue }
            guard selected == nil else { throw WorkflowError.invalid("Usa solo --sheets o --sheet una vez.") }
            guard index + 1 < args.count else { throw WorkflowError.invalid("Falta el valor de la selección de hojas.") }
            let value = args[index + 1]
            if flag == "--sheet" { selected = .named(value) }
            else {
                switch value {
                case "first-visible": selected = .firstVisible
                case "active": selected = .active
                case "all": selected = .all
                default: throw WorkflowError.invalid("Usa --sheets first-visible|active|all o --sheet «nombre exacto».")
                }
            }
            index += 2
        }
        return (remaining, selected)
    }
    private static func printWarnings(_ result: RecipeResult) {
        guard !result.warnings.isEmpty else { return }
        FileHandle.standardError.write(Data((result.warnings.map { "Aviso: " + $0 }.joined(separator: "\n") + "\n").utf8))
    }
    private static func help() {
        print("""
        Metatron · archivos locales, originales conservados
        convert <archivo> --to jpg [-o carpeta] [--quality 0.85]
        tool compress|resize|stripMetadata|extractText|zip <archivo> [--size 1920]
        ocr <archivo> | research <pdf> | simulate <archivo> --to png
        formats <archivo> | engines | watch <carpeta> --to jpg
        run <archivos…> --recipe receta.metatron.json [-o carpeta] [--json]
        goal <archivos…> --goal web|analysis [-o carpeta]
        document <archivo> --engine native|markitdown|docling [--engine-path ejecutable] [-o carpeta]
        transcribe <audio> [--to txt|md] [--locale es-CL] [-o carpeta]
        speech-status [--locale es-CL] | speech-install [--locale es-CL]
        sheets <archivo.xlsx> [--json]
        Opciones Excel para convert/run/goal/document/simulate/watch:
          --sheets first-visible|active|all | --sheet "Nombre exacto"
          all incluye hojas ocultas; cada conversión tabular genera un archivo por hoja.
        benchmark | assist <pregunta>
        """)
    }
    private static func makeFixture(_ folder: URL) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        guard let ctx = CGContext(data: nil, width: 1600, height: 1200, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { throw WorkflowError.emptyResult }
        ctx.setFillColor(CGColor(srgbRed: 0.98, green: 0.6, blue: 0.12, alpha: 1)); ctx.fill(CGRect(x: 0,y: 0,width: 1600,height: 1200))
        ctx.setFillColor(.black); ctx.fillEllipse(in: CGRect(x: 300,y: 300,width: 600,height: 600))
        guard let image = ctx.makeImage() else { throw WorkflowError.emptyResult }
        try Images.write(image, to: folder.appendingPathComponent("Prueba-Metatron.png"), format: .png, quality: 1)
        print(folder.path)
    }
}
