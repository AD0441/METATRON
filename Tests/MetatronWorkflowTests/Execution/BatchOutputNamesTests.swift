import Foundation
import Testing
import MetatronCore
@testable import MetatronWorkflow

struct BatchOutputNamesTests {
    @Test(arguments: ["targetSize", "research", "pdfTables", "reorderPDF", "redactPDF"])
    func sameNamedInputsProduceSeparateVerifiedResults(_ operation: String) async throws {
        let left = try Fixtures(), right = try Fixtures(), destination = try Fixtures()
        defer { left.clean(); right.clean(); destination.clean() }
        let inputs = operation == "targetSize"
            ? [try left.image(name: "same.png", width: 40, height: 20), try right.image(name: "same.png", width: 80, height: 20)]
            : [try left.pdf(name: "same.pdf"), try right.pdf(name: "same.pdf", changed: true)]
        let digests = try inputs.map(FileIntegrity.digest)
        var recipe = Recipe(name: "Batch", steps: [.init(action: operation, number: 500, text: operation == "redactPDF" ? "CONFIDENTIAL" : "1")], folderPath: destination.directory.path)
        recipe.writeReceipt = false
        let result = try await RecipeExecutor.execute(inputs: inputs, recipe: recipe)
        #expect(result.files.count == 2)
        #expect(Set(result.files.map(\.url)).count == 2)
        for output in result.files { #expect(try FileIntegrity.digest(output.url) == output.digest) }
        #expect(try inputs.map(FileIntegrity.digest) == digests)
        if operation == "targetSize" {
            #expect(try result.files.map { try Images.load($0.url).image.width } == [40, 80])
        }
    }
    @Test func occupiedDanglingLinkDoesNotFailPublicationOrGetReplaced() async throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let source = try fixture.image(width: 16, height: 8)
        let directory = fixture.directory.appendingPathComponent("out", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let link = directory.appendingPathComponent("photo-metatron.jpg")
        try FileManager.default.createSymbolicLink(atPath: link.path, withDestinationPath: "missing-target")
        var recipe = Recipe(name: "JPEG", steps: [.init(action: "convert.jpg")], folderPath: directory.path)
        recipe.writeReceipt = false
        let result = try await RecipeExecutor.execute(inputs: [source], recipe: recipe)
        #expect(result.files.count == 1)
        #expect(result.files[0].url != link)
        #expect(try FileManager.default.destinationOfSymbolicLink(atPath: link.path) == "missing-target")
    }
    @Test(arguments: ["report.v1", "report.tar"]) func plannerCountsDanglingLinksAndKeepsDirectoryNamesWithDots(_ folderName: String) throws {
        let fixture = try Fixtures(); defer { fixture.clean() }
        let link = fixture.directory.appendingPathComponent("occupied.txt")
        try FileManager.default.createSymbolicLink(atPath: link.path, withDestinationPath: "missing")
        #expect(OutputPlanner.unique(link).lastPathComponent == "occupied 2.txt")
        let folder = fixture.directory.appendingPathComponent(folderName, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let next = OutputPlanner.unique(folder)
        #expect(next.lastPathComponent == folderName + " 2")
        #expect(next.hasDirectoryPath)
    }
}
