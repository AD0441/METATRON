import AppKit
import MetatronCore
import MetatronWorkflow

/// Runs a ring action: opens an editor first if the tool needs one, then reports progress in a toast.
final class ActionRunner {
    static let shared = ActionRunner()
    enum Feedback {
        case started(String, Int)
        case finished(ActionOutcome, KQAction, [URL])
        case failed(Error)
    }
    private let workspace: WorkspaceStore
    private let feedback: ((Feedback) -> Void)?
    init(workspace: WorkspaceStore = .shared, feedback: ((Feedback) -> Void)? = nil) {
        self.workspace = workspace; self.feedback = feedback
    }
    private func report(_ event: Feedback) {
        if let feedback { feedback(event); return }
        switch event {
        case .started(let title, let total): ToastCenter.shared.showProgress(title: title, total: total)
        case .finished(let outcome, let action, let files): finish(outcome, action: action, files: files)
        case .failed(let error): ToastCenter.shared.showFailure(L("Couldn't finish"), detail: Self.message(for: error))
        }
    }

    func start(_ action: KQAction, files: [URL], progress: ((Double) -> Void)? = nil, completion: ((Bool) -> Void)? = nil) {
        guard !files.isEmpty else { return }
        if case .tool(let tool) = action, tool.needsEditor {
            EditorWindows.open(tool, files: files) { [weak self] params in
                self?.run(action, files: files, parameters: params)
            }
            return
        }
        run(action, files: files, parameters: .none, progress: progress, completion: completion)
    }

    func run(_ action: KQAction, files: [URL], parameters: ToolParameters,
             progress onProgress: ((Double) -> Void)? = nil, completion: ((Bool) -> Void)? = nil) {
        let settings = SettingsStore.shared
        report(.started(action.progressTitle, files.count))

        var recipe = MetatronWorkflow.Recipe(name: action.progressTitle, steps: [.init(action: action.id)], quality: settings.imageQuality, preserveMetadata: settings.keepMetadata)
        recipe.conversionOptions = settings.conversionOptions
        let inputBytes = files.reduce(Int64(0)) { $0 + FileIntegrity.bytes($1) }
        Task {
            do {
                let outputs = try await workspace.runRecipe(inputs: files, recipe: recipe, parameters: parameters) { done, total in
                    onProgress?(Double(done) / Double(total))
                }
                let outcome = ActionOutcome(outputs: outputs.filter { !$0.url.lastPathComponent.hasPrefix("metatron-") }.map(\.url), inputBytes: inputBytes, outputBytes: outputs.reduce(0) { $0 + $1.bytes })
                // Cleanup is allowed only after every input has a verified result.
                self.report(.finished(outcome, action, files))
                completion?(true)
            } catch {
                self.report(.failed(error))
                completion?(false)
            }
        }
    }

    @MainActor
    private func finish(_ outcome: ActionOutcome, action: KQAction, files: [URL]) {
        let settings = SettingsStore.shared
        if settings.playSound { NSSound(named: "Pop")?.play() }
        if settings.revealInFinder { NSWorkspace.shared.activateFileViewerSelecting(outcome.outputs) }
        var trashed: [TrashedOriginal] = []
        let isAudioTranscript: Bool
        if case .convert(let format) = action {
            isAudioTranscript = [.txt, .md].contains(format) && files.allSatisfy { FileKind.of($0) == .audio }
        } else { isAudioTranscript = false }
        // A transcript loses voice/timing information and never replaces a recording.
        if settings.trashOriginal, !isAudioTranscript, case .convert = action {
            trashed = OriginalTrash.move(files)
        }
        settings.addRecents(outcome.outputs)
        ToastCenter.shared.showSuccess(outcome, detail: summary(outcome, action: action, files: files),
                                       trashedOriginals: trashed)
    }

    /// The second line of the notification, tailored to what was done.
    @MainActor
    private func summary(_ outcome: ActionOutcome, action: KQAction, files: [URL]) -> String {
        var parts: [String] = []
        switch action {
        case .tool(.extractText), .tool(.extractPDFText):
            // Recognized text is most useful on the clipboard.
            let text = outcome.outputs.compactMap { try? String(contentsOf: $0, encoding: .utf8) }.joined(separator: "\n\n")
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            let words = text.split(whereSeparator: { $0.isWhitespace || $0.isNewline }).count
            return L("%d words · copied to the clipboard", words)
        case .tool(.compress), .tool(.compressPDF), .tool(.compressVideo):
            if let d = outcome.detail { parts.append(d) }
            parts.append(ByteText.change(from: outcome.inputBytes, to: outcome.outputBytes))
        case .tool(.split):
            parts.append(L("%d pages", outcome.outputs.count))
        case .tool(.frames):
            parts.append(L("%@ frames", outcome.detail ?? "0"))
        case .tool(.zip):
            parts.append(L("%d items", files.count))
            parts.append(ByteText.change(from: outcome.inputBytes, to: outcome.outputBytes))
        case .tool(.extract):
            let count = (try? FileManager.default.contentsOfDirectory(atPath: outcome.outputs.first?.path ?? "").count) ?? 0
            parts.append(L("%d items", count))
        case .tool(.merge):
            parts.append(L("%d files combined", files.count))
            parts.append(ByteText.string(outcome.outputBytes))
        case .tool(.protect):
            parts.append(L("Password protected"))
        case .tool(.stripMetadata):
            parts.append(L("Location and camera data removed"))
        case .tool:
            if let d = outcome.detail { parts.append(d) }
            parts.append(ByteText.string(outcome.outputBytes))
        case .convert(let format):
            let from = Set(files.map { $0.pathExtension.uppercased() }).sorted().joined(separator: ", ")
            parts.append("\(from) → \(format.label)")
            if let d = outcome.detail { parts.append(d) }
            parts.append(ByteText.string(outcome.outputBytes))
        }
        return parts.joined(separator: " · ")
    }

    /// A short, translated explanation of what went wrong.
    static func message(for error: Error) -> String {
        switch error {
        case MetatronError.unreadable(let url): return L("Couldn't read %@.", url.lastPathComponent)
        case MetatronError.unsupported(let what): return L("%@ isn't supported.", what)
        case MetatronError.writeFailed(let url): return L("Couldn't save %@.", url.lastPathComponent)
        case MetatronError.noText: return L("No text was found.")
        case MetatronError.noSubject: return L("No clear subject was found to cut out.")
        case MetatronError.needsEngine(let name): return L("This needs %@. Install it and try again (Settings → Engines).", name)
        case MetatronError.toolFailed(let tool, let message): return "\(tool): \(message)"
        case MetatronError.badData(let why): return why
        default: return error.localizedDescription
        }
    }

    /// Moves the results to the Trash and puts back originals that were trashed.
    func undo(outputs: [URL], originals: [TrashedOriginal]) {
        for url in outputs { try? FileManager.default.trashItem(at: url, resultingItemURL: nil) }
        for item in originals {
            try? FileManager.default.moveItem(at: item.location, to: item.original)
        }
    }
}

enum ByteText {
    static func string(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    /// "2.4 MB → 610 KB · 75% smaller"
    static func change(from a: Int64, to b: Int64) -> String {
        guard a > 0, b > 0 else { return string(b) }
        let base = "\(string(a)) → \(string(b))"
        let pct = Int((1 - Double(b) / Double(a)) * 100)
        if pct >= 1 { return base + " · " + L("%d%% smaller", pct) }
        if pct <= -1 { return base + " · " + L("%d%% larger", -pct) }
        return base
    }
}
