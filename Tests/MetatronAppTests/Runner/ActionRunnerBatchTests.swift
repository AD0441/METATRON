import Foundation
import Testing
import MetatronCore
@testable import MetatronWorkflow
@testable import Metatron

@MainActor struct ActionRunnerBatchTests {
    @Test(arguments: ["success", "failure", "cancelled"])
    func completionAndOriginalCleanupWaitForTheWholeBatch(outcome: String) async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let inputs = ["first.png", "second.png"].map { directory.appendingPathComponent($0) }
        for input in inputs { try Data("fixture".utf8).write(to: input) }
        let gate = BatchGate()
        let store = WorkspaceStore(directory: directory) { job, _, _ in
            if job.inputs == [inputs[1]] {
                await gate.wait()
                if outcome == "failure" { throw WorkflowError.invalid("Second input failed") }
                if outcome == "cancelled" { throw CancellationError() }
            }
            return RecipeResult(files: [PublishedFile(url: job.inputs[0].appendingPathExtension("jpg"), digest: "fixture", bytes: 1)], inputBytes: 7, elapsed: 0.01, warnings: [])
        }
        var eligibleForCleanup: [[URL]] = []
        var completions: [Bool] = []
        var failures = 0
        let runner = ActionRunner(workspace: store) { event in
            switch event {
            case .finished(_, _, let files): eligibleForCleanup.append(files)
            case .failed: failures += 1
            case .started: break
            }
        }
        runner.run(.convert(.jpg), files: inputs, parameters: .none, completion: { completions.append($0) })
        try await waitUntil { store.jobs.contains { $0.inputs == [inputs[1]] && $0.state == .running } }
        #expect(eligibleForCleanup.isEmpty)
        #expect(completions.isEmpty)
        await gate.release()
        try await waitUntil { !store.isRunning && !completions.isEmpty }
        #expect(completions == [outcome == "success"])
        #expect(eligibleForCleanup == (outcome == "success" ? [inputs] : []))
        #expect(failures == (outcome == "success" ? 0 : 1))
        #expect(inputs.allSatisfy { FileManager.default.fileExists(atPath: $0.path) })
    }
    private func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0..<500 {
            if condition() { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        Issue.record("Batch did not reach the expected state")
        throw WorkflowError.invalid("Test timeout")
    }
}
private actor BatchGate {
    private var opened = false
    private var continuation: CheckedContinuation<Void, Never>?
    func wait() async {
        if opened { return }
        await withCheckedContinuation { continuation = $0 }
    }
    func release() { opened = true; continuation?.resume(); continuation = nil }
}

@MainActor struct OriginalTrashTests {
    @Test(arguments: [OutputFormat.txt, .md])
    func transcriptsPreserveAudioInMixedSelections(_ format: OutputFormat) {
        let audio = URL(fileURLWithPath: "/tmp/recording.m4a")
        let document = URL(fileURLWithPath: "/tmp/document.pdf")
        #expect(OriginalTrash.eligible([audio, document], after: .convert(format)) == [document])
        #expect(OriginalTrash.eligible([audio], after: .convert(format)).isEmpty)
        #expect(OriginalTrash.eligible([audio], after: .convert(.wav)) == [audio])
        #expect(OriginalTrash.eligible([document], after: .tool(.extractPDFText)).isEmpty)
    }

    @Test func undoReportsAConflictingOriginalWithoutOverwritingEitherFile() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let original = directory.appendingPathComponent("original.txt"), location = directory.appendingPathComponent("saved-original.txt")
        try Data("new content".utf8).write(to: original); try Data("old content".utf8).write(to: location)
        var failures = 0
        let runner = ActionRunner(workspace: WorkspaceStore(directory: directory)) { if case .failed = $0 { failures += 1 } }
        runner.undo(outputs: [], originals: [TrashedOriginal(original: original, location: location)])
        #expect(failures == 1)
        #expect(try String(contentsOf: original, encoding: .utf8) == "new content")
        #expect(try String(contentsOf: location, encoding: .utf8) == "old content")
    }
    @Test func failedTrashDoesNotShiftTheIdentityOfALaterOriginal() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let first = directory.appendingPathComponent("first.png"), second = directory.appendingPathComponent("second.png")
        let location = directory.appendingPathComponent("trash-second")
        try Data("first".utf8).write(to: first); try Data("second".utf8).write(to: second)
        let records = OriginalTrash.move([first, second]) { input in
            if input == first { throw WorkflowError.invalid("Simulated trash failure") }
            try FileManager.default.moveItem(at: input, to: location)
            return location
        }
        #expect(records == [TrashedOriginal(original: second, location: location)])
        let runner = ActionRunner(workspace: WorkspaceStore(directory: directory), feedback: { _ in })
        runner.undo(outputs: [], originals: records)
        #expect(try String(contentsOf: first, encoding: .utf8) == "first")
        #expect(try String(contentsOf: second, encoding: .utf8) == "second")
    }
}
