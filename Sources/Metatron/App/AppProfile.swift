import Foundation
import CryptoKit

/// One identity for workspace, preferences, instance locking and relaunch.
struct AppProfile {
    static let productionDirectory = URL.applicationSupportDirectory.appendingPathComponent("METATRON", isDirectory: true)
    static let current = AppProfile(arguments: CommandLine.arguments, environment: ProcessInfo.processInfo.environment,
                                    reviewBuild: Bundle.main.object(forInfoDictionaryKey: "MetatronReviewBuild") as? Bool == true)
    let directory: URL
    let defaults: UserDefaults
    let preferencesDomain: String?
    let isIsolated: Bool
    let reopenNotification: Notification.Name
    var lockURL: URL { directory.appendingPathComponent("instance.lock") }
    var launchArguments: [String] { isIsolated ? ["--data-dir", directory.path] : [] }

    init(arguments: [String], environment: [String: String] = [:], reviewBuild: Bool = false,
         bundleURL: URL = Bundle.main.bundleURL, bundleIdentifier: String? = Bundle.main.bundleIdentifier) {
        var requested = environment["METATRON_PROFILE_DIRECTORY"].flatMap { $0.isEmpty ? nil : $0 }
        if let index = arguments.firstIndex(of: "--data-dir"), arguments.indices.contains(index + 1) {
            requested = arguments[index + 1]
        }
        let chosen = requested.map { URL(fileURLWithPath: $0, isDirectory: true) }
            ?? (reviewBuild ? bundleURL.deletingLastPathComponent().appendingPathComponent("Perfil", isDirectory: true) : Self.productionDirectory)
        directory = chosen.resolvingSymlinksInPath().standardizedFileURL
        isIsolated = requested != nil || reviewBuild
        if isIsolated {
            let digest = SHA256.hash(data: Data(directory.path.utf8)).map { String(format: "%02x", $0) }.joined()
            let domain = "local.metatron.profile." + digest
            guard let preferences = UserDefaults(suiteName: domain) else {
                preconditionFailure("No se pudieron abrir las preferencias del perfil aislado.")
            }
            defaults = preferences; preferencesDomain = domain
            reopenNotification = Notification.Name("local.metatron.reopen." + digest)
        } else {
            defaults = .standard; preferencesDomain = bundleIdentifier
            reopenNotification = Notification.Name("local.metatron.reopen")
        }
    }
}
