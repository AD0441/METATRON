import Foundation
import Testing
import MetatronWorkflow
@testable import Metatron

@MainActor struct FileMoveHistoryTests {
    @Test func undoAndMoveCannotOverwriteEachOthersRecoveryRecord() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let first = directory.appendingPathComponent("first.txt"), second = directory.appendingPathComponent("second.txt")
        try Data("first".utf8).write(to: first); try Data("second".utf8).write(to: second)
        let target = directory.appendingPathComponent("destination", isDirectory: true)
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        let gate = MoveGate()
        let history = FileMoveHistory(directory: directory, undo: { records in
            await gate.wait()
            try await FileMoveTransaction.undo(records)
        })
        try await history.move([first], to: target)
        let record = directory.appendingPathComponent("last-move.json")
        let originalRecord = try Data(contentsOf: record)
        let undo = Task { try await history.undo() }
        for _ in 0..<100 where !history.isRunning { try await Task.sleep(for: .milliseconds(5)) }
        try #require(history.isRunning)
        await #expect(throws: WorkflowError.self) { try await history.move([second], to: target) }
        #expect(try Data(contentsOf: record) == originalRecord)
        #expect(FileManager.default.fileExists(atPath: second.path))
        await gate.release(); try await undo.value
        #expect(FileManager.default.fileExists(atPath: first.path))
        try await history.move([second], to: target)
        let latest = try JSONDecoder().decode([MovedFile].self, from: Data(contentsOf: record))
        #expect(latest.count == 1)
        #expect(try Data(contentsOf: record) != originalRecord)
        #expect(!FileManager.default.fileExists(atPath: second.path))
    }
}
private actor MoveGate {
    private var continuation: CheckedContinuation<Void, Never>?
    private var opened = false
    func wait() async { if !opened { await withCheckedContinuation { continuation = $0 } } }
    func release() { opened = true; continuation?.resume(); continuation = nil }
}
