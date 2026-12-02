import AppKit

struct TrashedOriginal: Equatable {
    let original: URL
    let location: URL
}

enum OriginalTrash {
    static func move(_ files: [URL], using move: (URL) throws -> URL? = { url in
        var location: NSURL?
        try FileManager.default.trashItem(at: url, resultingItemURL: &location)
        return location as URL?
    }) -> [TrashedOriginal] {
        var moved: [TrashedOriginal] = []
        var seen: Set<URL> = []
        for original in files where seen.insert(original.standardizedFileURL).inserted {
            if let location = try? move(original) {
                moved.append(TrashedOriginal(original: original, location: location))
            }
        }
        return moved
    }
}
