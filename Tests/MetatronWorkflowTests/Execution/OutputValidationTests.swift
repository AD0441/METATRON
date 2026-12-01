import Foundation
import MetatronCore
import Testing
@testable import MetatronWorkflow

struct OutputValidationTests {
    @Test(arguments: ["json", "plist", "csv", "tsv"])
    func malformedStructuredOutputIsRejected(_ ext: String) throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let file = fixture.directory.appendingPathComponent("broken." + ext)
        try Data((ext == "json" ? "{broken" : ext == "plist" ? "<plist>" : "name,value\n\"unfinished,1").utf8).write(to: file)
        #expect(throws: (any Error).self) { try FileIntegrity.validate(file) }
    }
    @Test func validEmptySheetAndEscapedQuotesRemainValid() throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        for (name, text) in [("empty.csv", "\n"), ("escaped.csv", "name,value\n\"A\"\"B\",1\n"), ("empty.json", "[]")] {
            let file = fixture.directory.appendingPathComponent(name); try Data(text.utf8).write(to: file)
            try FileIntegrity.validate(file)
        }
    }
    @Test func nonMediaBytesCannotPassAsAnAudioResult() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let file = fixture.directory.appendingPathComponent("broken.wav")
        try Data("not audio".utf8).write(to: file)
        await #expect(throws: (any Error).self) { try await FileIntegrity.validateForPublication(file) }
    }
}
