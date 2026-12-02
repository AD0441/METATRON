import Foundation
import Testing
@testable import Metatron

@MainActor struct AppProfileTests {
    @Test func explicitProfilesSeparatePreferencesLocksAndReopenEvents() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let first = AppProfile(arguments: ["METATRON", "--data-dir", root.appendingPathComponent("first").path])
        let second = AppProfile(arguments: ["METATRON", "--data-dir", root.appendingPathComponent("second").path])
        defer {
            if let domain = first.preferencesDomain { first.defaults.removePersistentDomain(forName: domain) }
            if let domain = second.preferencesDomain { second.defaults.removePersistentDomain(forName: domain) }
        }
        first.defaults.set("first-only", forKey: "profile-probe")
        #expect(second.defaults.string(forKey: "profile-probe") == nil)
        #expect(first.lockURL != second.lockURL)
        #expect(first.reopenNotification != second.reopenNotification)
        #expect(first.launchArguments == ["--data-dir", first.directory.path])
        #expect(first.isIsolated && second.isIsolated)
    }
    @Test func reviewBundleAndRelaunchUseTheSameSeparateDirectory() {
        let bundle = URL(fileURLWithPath: "/tmp/Review/METATRON Revisión.app", isDirectory: true)
        let review = AppProfile(arguments: ["METATRON"], reviewBuild: true, bundleURL: bundle)
        let relaunched = AppProfile(arguments: ["METATRON"] + review.launchArguments, reviewBuild: true, bundleURL: bundle)
        #expect(review.isIsolated)
        #expect(review.directory.path == "/private/tmp/Review/Perfil" || review.directory.path == "/tmp/Review/Perfil")
        #expect(review.directory == relaunched.directory)
        #expect(review.preferencesDomain == relaunched.preferencesDomain)
        #expect(review.lockURL != AppProfile.productionDirectory.appendingPathComponent("instance.lock"))
    }
    @Test func commandLineProfileWinsOverTheTestEnvironment() {
        let profile = AppProfile(arguments: ["METATRON", "--data-dir", "/tmp/explicit-review"], environment: ["METATRON_PROFILE_DIRECTORY": "/tmp/test-review"])
        #expect(profile.directory.lastPathComponent == "explicit-review")
        let ordinary = AppProfile(arguments: ["METATRON"], bundleIdentifier: "local.metatron.app")
        #expect(!ordinary.isIsolated)
        #expect(ordinary.launchArguments.isEmpty)
        #expect(ordinary.preferencesDomain == "local.metatron.app")
    }
    @Test(arguments: [["METATRON", "--data-dir"], ["METATRON", "--data-dir", ""], ["METATRON", "--data-dir", "--other"]])
    func invalidProfileArgumentsCannotFallBackToTheInstalledProfile(_ arguments: [String]) {
        let profile = AppProfile(arguments: arguments)
        #expect(profile.startupFailure != nil)
        #expect(profile.isIsolated)
        #expect(profile.directory != AppProfile.productionDirectory)
    }
    @Test func reviewRejectsTheProductionDirectoryItsChildrenAndAliases() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let alias = root.appendingPathComponent("stable-alias")
        try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: AppProfile.productionDirectory)
        for path in [AppProfile.productionDirectory, AppProfile.productionDirectory.appendingPathComponent("review"), alias] {
            let profile = AppProfile(arguments: ["METATRON", "--data-dir", path.path], reviewBuild: true)
            #expect(profile.startupFailure != nil)
            #expect(profile.directory != path.resolvingSymlinksInPath().standardizedFileURL)
            #expect(profile.lockURL != AppProfile.productionDirectory.appendingPathComponent("instance.lock"))
        }
    }

    @Test func danglingProfileAliasesCannotBecomeWritableAfterValidation() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let missing = root.appendingPathComponent("not-created", isDirectory: true)
        let alias = root.appendingPathComponent("alias")
        try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: missing)
        for path in [alias, alias.appendingPathComponent("child")] {
            let profile = AppProfile(arguments: ["METATRON", "--data-dir", path.path], reviewBuild: true)
            #expect(profile.startupFailure != nil)
            #expect(profile.directory != path.standardizedFileURL)
        }
        #expect(AppProfile(arguments: ["METATRON", "--data-dir", missing.path]).startupFailure == nil)
    }

}
