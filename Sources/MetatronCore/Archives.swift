import Foundation

/// ZIP and friends, using the `zip`, `tar` (libarchive) and `gzip` tools that ship with macOS.
public enum Archives {
    static let zipTool = URL(fileURLWithPath: "/usr/bin/zip")
    static let tarTool = URL(fileURLWithPath: "/usr/bin/tar")

    /// Packs files and folders into one ZIP, skipping Finder clutter.
    public static func zip(_ items: [URL], to output: URL) async throws {
        let prepared = try prepareZIPInputs(items)
        defer { if let folder = prepared.namespace { try? FileManager.default.removeItem(at: folder) } }
        try? FileManager.default.removeItem(at: output)
        for item in prepared.items {
            // Each item is added relative to its own folder, so the ZIP has no long paths.
            try await Engines.run(zipTool, ["-r", "-y", "-q", "-X", output.path, "./" + item.lastPathComponent,
                                            "-x", "*.DS_Store", "-x", "__MACOSX/*"],
                                  currentDirectory: item.deletingLastPathComponent())
        }
        guard FileManager.default.fileExists(atPath: output.path) else { throw MetatronError.writeFailed(output) }
    }

    /// ZIP updates a same-named member silently. Stage only collisions into distinct root names.
    private static func prepareZIPInputs(_ items: [URL]) throws -> (items: [URL], namespace: URL?) {
        let names = items.map { $0.lastPathComponent.precomposedStringWithCanonicalMapping.lowercased() }
        guard Set(names).count != names.count else { return (items, nil) }
        let fm = FileManager.default
        let namespace = try temporaryFolder()
        do {
            let types = try items.map { try fm.attributesOfItem(atPath: $0.path)[.type] as? FileAttributeType }
            let roots = Swift.zip(items, types).map { namespace.appendingPathComponent($0.0.lastPathComponent, isDirectory: $0.1 == .typeDirectory) }
            // Reserve every original name before choosing alternatives for duplicates.
            var reserved = Set(roots.map(OutputPlanner.collisionKey))
            var encountered: Set<String> = []
            var staged: [URL] = []
            for (index, item) in items.enumerated() {
                try Task.checkCancellation()
                let root = roots[index]
                if encountered.insert(OutputPlanner.collisionKey(root)).inserted {
                    staged.append(item)
                    continue
                }
                let target = OutputPlanner.unique(root, reserved: &reserved)
                if types[index] == .typeRegular, (try? fm.linkItem(at: item, to: target)) != nil {
                    // zip only reads the temporary link; the original path is never moved.
                } else { try fm.copyItem(at: item, to: target) }
                staged.append(target)
            }
            return (staged, namespace)
        } catch {
            try? fm.removeItem(at: namespace)
            throw error
        }
    }

    public static func tarGz(folder: URL, to output: URL) async throws {
        try await Engines.run(tarTool, ["-czf", output.path, "-C", folder.path, "."])
    }

    /// Unpacks an archive into `folder`. Handles ZIP, TAR (any compression), 7Z, RAR, CPIO, XAR,
    /// and single-file .gz / .bz2.
    public static func extract(_ archive: URL, into folder: URL) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let name = archive.lastPathComponent.lowercased()
        let isTar = name.contains(".tar.") || name.hasSuffix(".tgz") || name.hasSuffix(".tbz") || name.hasSuffix(".tbz2") || name.hasSuffix(".txz")
        if !isTar, name.hasSuffix(".gz") || name.hasSuffix(".bz2") {
            // A single compressed file, not a folder of files.
            let tool = name.hasSuffix(".gz") ? "/usr/bin/gunzip" : "/usr/bin/bunzip2"
            let out = folder.appendingPathComponent(archive.deletingPathExtension().lastPathComponent)
            try await Engines.run(URL(fileURLWithPath: "/bin/sh"), ["-c", "\"\(tool)\" -c \"$0\" > \"$1\"", archive.path, out.path])
            return
        }
        try await Engines.run(tarTool, ["-xf", archive.path, "-C", folder.path])
        // Drop the resource-fork folder some Mac ZIPs carry.
        try? FileManager.default.removeItem(at: folder.appendingPathComponent("__MACOSX"))
    }

    /// The archive's name without any of its extensions ("Photos.tar.gz" → "Photos").
    public static func baseName(_ url: URL) -> String {
        var name = url.lastPathComponent
        for suffix in FileKind.archiveSuffixes.sorted(by: { $0.count > $1.count }) where name.lowercased().hasSuffix(suffix) {
            name = String(name.dropLast(suffix.count))
            break
        }
        return name
    }

    /// If extracting produced a single folder, use it directly instead of nesting it.
    static func flatten(_ folder: URL) throws -> URL {
        let items = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.isDirectoryKey])
            .filter { !$0.lastPathComponent.hasPrefix(".") }
        guard items.count == 1, items[0].hasDirectoryPath else { return folder }
        return items[0]
    }

    static func temporaryFolder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("metatron-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}
