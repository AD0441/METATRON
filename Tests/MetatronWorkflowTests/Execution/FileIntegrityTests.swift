import Foundation
import MetatronWorkflow
import Testing

struct FileIntegrityTests {
    @Test func byteCountReflectsRewritesOfTheSameURL() throws {
        let fixture = try Fixtures()
        defer { fixture.clean() }
        let url = fixture.directory.appendingPathComponent("changing.bin")
        try Data(repeating: 1, count: 4_096).write(to: url)
        #expect(FileIntegrity.bytes(url) == 4_096)
        // Prime Foundation's URL resource cache, as repeated JPEG encodes do.
        _ = try url.resourceValues(forKeys: [.fileSizeKey])
        try Data(repeating: 2, count: 64).write(to: url)
        #expect(FileIntegrity.bytes(url) == 64)
        try Data(repeating: 3, count: 8_192).write(to: url)
        #expect(FileIntegrity.bytes(url) == 8_192)
    }
}
