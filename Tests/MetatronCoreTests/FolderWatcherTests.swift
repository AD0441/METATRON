import Testing
import Foundation
@testable import MetatronCore

private final class WatchedFiles: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [URL] = []
    func receive(_ url: URL) { lock.lock(); defer { lock.unlock() }; storage.append(url) }
    var files: [URL] { lock.lock(); defer { lock.unlock() }; return storage }
}
struct FolderWatcherTests {
    @Test(.timeLimit(.minutes(1))) func reportsStableArrivalsOnceAndIgnoresExistingOrTemporaryFiles() async throws {
        let root = try directory(); defer { try? FileManager.default.removeItem(at: root) }
        try Data("existing".utf8).write(to: root.appendingPathComponent("old.txt"))
        let received = WatchedFiles()
        let watcher = FolderWatcher(folder: root, interval: 0.05, onFile: received.receive)
        #expect(watcher.start()); #expect(watcher.start())
        defer { watcher.stop() }
        try Data("temporary".utf8).write(to: root.appendingPathComponent("partial.part"))
        try FileManager.default.createDirectory(at: root.appendingPathComponent("subfolder"), withIntermediateDirectories: true)
        let input = root.appendingPathComponent("new.txt")
        try Data("first".utf8).write(to: input)
        try await Task.sleep(for: .milliseconds(70))
        try Data("second-chunk".utf8).write(to: input)
        try await waitUntil { received.files.count == 1 }
        try await Task.sleep(for: .milliseconds(200))
        #expect(received.files == [input])
    }

    @Test(.timeLimit(.minutes(1))) func stoppingInvalidatesChecksAndRestartDoesNotReplayPausedArrivals() async throws {
        let root = try directory(); defer { try? FileManager.default.removeItem(at: root) }
        let received = WatchedFiles()
        let watcher = FolderWatcher(folder: root, interval: 0.05, onFile: received.receive)
        #expect(watcher.start()); defer { watcher.stop() }
        try Data("first".utf8).write(to: root.appendingPathComponent("cancel.txt"))
        try await Task.sleep(for: .milliseconds(60))
        watcher.stop()
        // Sleep is a minimum delay: a callback may already have finished before stop under load.
        let beforePause = received.files
        try Data("paused".utf8).write(to: root.appendingPathComponent("paused.txt"))
        try await Task.sleep(for: .milliseconds(200))
        #expect(received.files == beforePause)
        #expect(watcher.start())
        let last = root.appendingPathComponent("after-resume.txt")
        try Data("new arrival".utf8).write(to: last)
        try await waitUntil { received.files.count == beforePause.count + 1 }
        #expect(received.files == beforePause + [last])
    }

    @Test(.timeLimit(.minutes(1))) func burstProducesOneEventPerFile() async throws {
        let root = try directory(); defer { try? FileManager.default.removeItem(at: root) }
        let received = WatchedFiles()
        let watcher = FolderWatcher(folder: root, interval: 0.03, onFile: received.receive)
        #expect(watcher.start()); defer { watcher.stop() }
        for index in 0..<25 { try Data("test".utf8).write(to: root.appendingPathComponent("\(index).txt")) }
        try await waitUntil { received.files.count == 25 }
        #expect(Set(received.files).count == 25)
    }

    @Test func stabilitySamplesReflectChangesAtTheSameURL() throws {
        let root = try directory()
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("copying.txt")
        try Data(repeating: 1, count: 128).write(to: url)
        let first = try #require(FolderWatcher.stamp(url))
        #expect(first.bytes == 128)
        try Data(repeating: 2, count: 256).write(to: url)
        let changedDate = try #require(first.modified).addingTimeInterval(2)
        try FileManager.default.setAttributes([.modificationDate: changedDate], ofItemAtPath: url.path)
        let growing = try #require(FolderWatcher.stamp(url))
        #expect(growing.bytes == 256)
        #expect(growing.modified != first.modified)
        #expect(growing != first)
        try Data(repeating: 3, count: 256).write(to: url)
        try FileManager.default.setAttributes([.modificationDate: changedDate.addingTimeInterval(2)], ofItemAtPath: url.path)
        let sameSize = try #require(FolderWatcher.stamp(url))
        #expect(sameSize.bytes == growing.bytes)
        #expect(sameSize.modified != growing.modified)
        #expect(sameSize != growing)
    }

    @Test func stabilitySamplesRejectASymlinkReplacingACachedFile() throws {
        let root = try directory()
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("incoming.txt")
        let target = root.appendingPathComponent("other.txt")
        try Data("regular file".utf8).write(to: url)
        try Data("other content".utf8).write(to: target)
        _ = try #require(FolderWatcher.stamp(url))
        try FileManager.default.removeItem(at: url)
        try FileManager.default.createSymbolicLink(at: url, withDestinationURL: target)
        #expect(FolderWatcher.stamp(url) == nil)
    }

    @Test func unavailableFolderReportsStartupFailure() {
        let watcher = FolderWatcher(folder: URL(fileURLWithPath: "/nonexistent/metatron-watch-test")) { _ in Issue.record("No files expected") }
        #expect(watcher.start() == false)
        watcher.stop()
    }
    private func directory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true); return url
    }
    private func waitUntil(_ predicate: () -> Bool) async throws {
        let limit = ContinuousClock.now.advanced(by: .seconds(5))
        while !predicate(), ContinuousClock.now < limit { try await Task.sleep(for: .milliseconds(20)) }
        try #require(predicate(), "The folder event was not delivered")
    }
}
