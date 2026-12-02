import Foundation
import Testing
@testable import MetatronWorkflow

struct RecipeTrustTests {
    @Test func importedRecipeCannotSelectAnExecutable() throws {
        let recipe = Recipe(name: "Imported", steps: [.init(action: "documentAdvanced", text: "markitdown")])
        var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(recipe)) as? [String: Any])
        json["documentEnginePath"] = "/tmp/untrusted-program"
        let imported = try JSONDecoder().decode(Recipe.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(imported.documentEnginePath == nil)
        #expect(imported.steps == recipe.steps)
    }
    @Test func exportedRecipeDoesNotDistributeLocalExecutables() throws {
        var recipe = Recipe(name: "Local", steps: [.init(action: "documentAdvanced", text: "markitdown")])
        recipe.documentEnginePath = "/local/explicitly-configured/markitdown"
        let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(recipe)) as? [String: Any])
        #expect(json["documentEnginePath"] == nil)
        // The explicitly configured in-memory value remains usable by the engine.
        #expect(recipe.documentEnginePath == "/local/explicitly-configured/markitdown")
    }
}
