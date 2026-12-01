import Foundation
import OSLog

/// A fixed, short window merges Open With events without losing distinct files or delaying forever.
final class ContextOpenRequests {
    typealias Schedule = (@escaping @MainActor () -> Void) -> Void
    private let schedule: Schedule
    private let present: ([URL], Int) -> Void
    private var pending: [URL] = []
    private var seen: Set<URL> = []
    private var requests = 0
    private var scheduledID: UUID?
    private let timing = Logger(subsystem: "local.metatron.app", category: "context-timing")
    init(schedule: @escaping Schedule = { callback in
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) { callback() }
    }, present: @escaping ([URL], Int) -> Void) { self.schedule = schedule; self.present = present }
    func submit(_ urls: [URL]) {
        let files = urls.filter(\.isFileURL)
        guard !files.isEmpty else { return }
        for url in files {
            let key = url.standardizedFileURL
            if seen.insert(key).inserted { pending.append(url) }
        }
        requests += 1
        guard scheduledID == nil else { return }
        let id = UUID(); scheduledID = id
        schedule { [weak self] in
            guard let self, self.scheduledID == id else { return }
            let files = self.pending, count = self.requests
            self.cancel()
            self.timing.notice("context-open-batch requests=\(count) files=\(files.count)")
            self.present(files, count)
        }
    }
    func cancel() { scheduledID = nil; pending = []; seen = []; requests = 0 }
}

/// Every queued presentation/progress/close callback belongs to exactly one generation.
final class ContextPresentationSession {
    private(set) var id = UUID()
    @discardableResult func begin() -> UUID { id = UUID(); return id }
    @discardableResult func apply(ifCurrent expected: UUID, _ action: () -> Void) -> Bool {
        guard expected == id else { return false }
        action(); return true
    }
}
