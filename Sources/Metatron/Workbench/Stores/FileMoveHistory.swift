import Foundation
import MetatronWorkflow

/// Owns both operations and their one recovery record for a workspace.
@MainActor final class FileMoveHistory {
    typealias Move = @Sendable ([URL], URL) async throws -> [MovedFile]
    typealias Undo = @Sendable ([MovedFile]) async throws -> Void
    private let record: URL
    private let moveFiles: Move
    private let undoFiles: Undo
    private(set) var isRunning = false

    init(directory: URL, move: @escaping Move = { try await FileMoveTransaction.move($0, into: $1) },
         undo: @escaping Undo = { try await FileMoveTransaction.undo($0) }) {
        record = directory.appendingPathComponent("last-move.json")
        moveFiles = move; undoFiles = undo
    }
    func move(_ files: [URL], to destination: URL) async throws {
        guard !isRunning else { throw WorkflowError.invalid("Espera a que termine el movimiento o su reversión.") }
        isRunning = true; defer { isRunning = false }
        let records = try await moveFiles(files, destination)
        do { try JSONEncoder().encode(records).write(to: record, options: .atomic) }
        catch { try await undoFiles(records); throw error }
    }
    func undo() async throws {
        guard !isRunning else { throw WorkflowError.invalid("Espera a que termine el movimiento o su reversión.") }
        isRunning = true; defer { isRunning = false }
        let bytes = try Data(contentsOf: record)
        let records = try JSONDecoder().decode([MovedFile].self, from: bytes)
        try await undoFiles(records)
        // An external replacement must not be removed as if it were our old record.
        guard try Data(contentsOf: record) == bytes else { throw WorkflowError.invalid("El registro de movimiento cambió; se conserva para revisión.") }
        try FileManager.default.removeItem(at: record)
    }
}
