import Foundation
import Testing
@testable import MetatronCore

struct ArchiveBatchTests {
    @Test func duplicateBasenamesKeepAllBytesAndReserveOriginalNames() async throws {
        let fixture = try ArchiveFixture(); defer { fixture.clean() }
        let left = try fixture.file("left/same.txt", text: "left")
        let right = try fixture.file("right/same.txt", text: "right")
        let reserved = try fixture.file("left/same 2.txt", text: "reserved")
        let archive = fixture.root.appendingPathComponent("batch.zip")
        try await Archives.zip([left, right, reserved], to: archive)
        let extracted = fixture.root.appendingPathComponent("extracted", isDirectory: true)
        try await Archives.extract(archive, into: extracted)
        let members = try FileManager.default.contentsOfDirectory(at: extracted, includingPropertiesForKeys: nil)
        #expect(members.count == 3)
        #expect(try String(contentsOf: extracted.appendingPathComponent("same.txt"), encoding: .utf8) == "left")
        #expect(try String(contentsOf: extracted.appendingPathComponent("same 2.txt"), encoding: .utf8) == "reserved")
        #expect(try String(contentsOf: extracted.appendingPathComponent("same 3.txt"), encoding: .utf8) == "right")
        #expect(try String(contentsOf: left, encoding: .utf8) == "left")
        #expect(try String(contentsOf: right, encoding: .utf8) == "right")
    }
    @Test func leadingHyphenIsAFileNameNotAZipOption() async throws {
        let fixture = try ArchiveFixture(); defer { fixture.clean() }
        let source = try fixture.file("-notes.txt", text: "notes")
        let archive = fixture.root.appendingPathComponent("notes.zip")
        try await Archives.zip([source], to: archive)
        let extracted = fixture.root.appendingPathComponent("extracted", isDirectory: true)
        try await Archives.extract(archive, into: extracted)
        #expect(try String(contentsOf: extracted.appendingPathComponent("-notes.txt"), encoding: .utf8) == "notes")
    }
    @Test func collidingDirectoriesAndSymlinksKeepTheirTypes() async throws {
        let fixture = try ArchiveFixture(); defer { fixture.clean() }
        let child = try fixture.file("left/item/payload.txt", text: "directory")
        let regular = try fixture.file("right/item", text: "regular")
        let link = fixture.root.appendingPathComponent("link/item")
        try FileManager.default.createDirectory(at: link.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(atPath: link.path, withDestinationPath: "missing")
        let archive = fixture.root.appendingPathComponent("types.zip")
        try await Archives.zip([child.deletingLastPathComponent(), link, regular], to: archive)
        let extracted = fixture.root.appendingPathComponent("extracted", isDirectory: true)
        try await Archives.extract(archive, into: extracted)
        #expect(try String(contentsOf: extracted.appendingPathComponent("item/payload.txt"), encoding: .utf8) == "directory")
        #expect(try FileManager.default.destinationOfSymbolicLink(atPath: extracted.appendingPathComponent("item 2").path) == "missing")
        #expect(try String(contentsOf: extracted.appendingPathComponent("item 3"), encoding: .utf8) == "regular")
    }
}
private struct ArchiveFixture {
    let root: URL
    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }
    func file(_ relative: String, text: String) throws -> URL {
        let path = root.appendingPathComponent(relative)
        try FileManager.default.createDirectory(at: path.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: path); return path
    }
    func clean() { try? FileManager.default.removeItem(at: root) }
}
