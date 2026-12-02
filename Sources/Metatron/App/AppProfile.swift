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
    let startupFailure: String?
    var lockURL: URL { directory.appendingPathComponent("instance.lock") }
    var launchArguments: [String] { isIsolated ? ["--data-dir", directory.path] : [] }

    init(arguments: [String], environment: [String: String] = [:], reviewBuild: Bool = false,
         bundleURL: URL = Bundle.main.bundleURL, bundleIdentifier: String? = Bundle.main.bundleIdentifier) {
        var requested = environment["METATRON_PROFILE_DIRECTORY"].flatMap { $0.isEmpty ? nil : $0 }
        var invalid: String?
        let hasDirectoryFlag = arguments.contains("--data-dir")
        if let index = arguments.firstIndex(of: "--data-dir") {
            if arguments.indices.contains(index + 1),
               !arguments[index + 1].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
               !arguments[index + 1].hasPrefix("--") {
                requested = arguments[index + 1]
            } else { invalid = "--data-dir requiere una carpeta de revisión válida." }
        }
        isIsolated = requested != nil || reviewBuild || hasDirectoryFlag
        var chosen = requested.map { URL(fileURLWithPath: $0, isDirectory: true) }
            ?? (reviewBuild ? bundleURL.deletingLastPathComponent().appendingPathComponent("Perfil", isDirectory: true) : Self.productionDirectory)
        if isIsolated && Self.hasDanglingSymlink(chosen) {
            invalid = "El perfil de revisión no admite enlaces con un destino inexistente o inaccesible."
        }
        chosen = chosen.resolvingSymlinksInPath().standardizedFileURL
        let production = Self.productionDirectory.resolvingSymlinksInPath().standardizedFileURL.path
        if isIsolated && (chosen.path == production || chosen.path.hasPrefix(production + "/")) {
            invalid = "El perfil de revisión debe estar fuera del perfil de METATRON instalado."
        }
        if invalid != nil {
            // SwiftUI can construct its store before the delegate displays the startup error.
            // It must never fall back to the installed workspace in that interval.
            chosen = FileManager.default.temporaryDirectory.appendingPathComponent("metatron-invalid-profile-" + UUID().uuidString, isDirectory: true)
        }
        directory = chosen
        startupFailure = invalid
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
    private static func hasDanglingSymlink(_ url: URL) -> Bool {
        var component = url.standardizedFileURL
        let files = FileManager.default
        while component.path != "/" {
            if (try? files.destinationOfSymbolicLink(atPath: component.path)) != nil,
               !files.fileExists(atPath: component.path) { return true }
            component = component.deletingLastPathComponent()
        }
        return false
    }

}
