import Foundation
import Testing
@testable import Metatron

@MainActor struct ContextOpenRequestTests {
    @Test func burstCoalescesOnceAndRetainsAllDistinctFilesInOrder() {
        var scheduled: [@MainActor () -> Void] = []
        var deliveries: [([URL], Int)] = []
        let requests = ContextOpenRequests(schedule: { scheduled.append($0) }) { deliveries.append(($0, $1)) }
        let files = (0..<50).map { URL(fileURLWithPath: "/tmp/burst-\($0).png") }
        for _ in 0..<31 { requests.submit(files) }
        requests.submit([URL(fileURLWithPath: "/tmp/extra.png")])
        #expect(scheduled.count == 1)
        #expect(deliveries.isEmpty)
        scheduled[0]()
        #expect(deliveries.count == 1)
        #expect(deliveries[0].0 == files + [URL(fileURLWithPath: "/tmp/extra.png")])
        #expect(deliveries[0].1 == 32)
    }
    @Test func cancellingPendingOpensCannotDeliverOrConsumeANewerBatch() {
        var scheduled: [@MainActor () -> Void] = []
        var files: [URL] = []
        let requests = ContextOpenRequests(schedule: { scheduled.append($0) }) { batch, _ in files += batch }
        requests.submit([URL(fileURLWithPath: "/tmp/old.png")])
        requests.cancel()
        let newest = URL(fileURLWithPath: "/tmp/new.png")
        requests.submit([newest])
        scheduled[0]()
        #expect(files.isEmpty)
        scheduled[1]()
        #expect(files == [newest])
    }
    @Test func identicalCatalogPreservesVisibleSelectionButNewFilesResetIt() {
        let model = RingModel()
        let files = [URL(fileURLWithPath: "/tmp/context.txt")]
        #expect(model.load(files: files))
        model.page = 2; model.hovered = 0
        #expect(!model.load(files: files, preservingUnchanged: true))
        #expect(model.page == 2 && model.hovered == 0)
        #expect(model.load(files: [URL(fileURLWithPath: "/tmp/new.csv")], preservingUnchanged: true))
        #expect(model.hovered == nil)
        #expect(model.load(files: files))
        #expect(model.files == files)
    }
    @Test func deliveryStartsAFreshWindowWithoutATrailingDebounce() {
        var scheduled: [@MainActor () -> Void] = []
        var counts: [Int] = []
        let requests = ContextOpenRequests(schedule: { scheduled.append($0) }) { _, count in counts.append(count) }
        let file = URL(fileURLWithPath: "/tmp/file.png")
        requests.submit([file]); scheduled[0]()
        requests.submit([file]); scheduled[1]()
        #expect(counts == [1, 1])
    }
    @Test func obsoleteRevealProgressAndCloseCallbacksDoNotMutateTheNewPresentation() {
        let session = ContextPresentationSession()
        let first = session.begin()
        var changes: [String] = []
        let newer = session.begin()
        #expect(!session.apply(ifCurrent: first) { changes.append("reveal old") })
        #expect(!session.apply(ifCurrent: first) { changes.append("progress old") })
        #expect(!session.apply(ifCurrent: first) { changes.append("close old") })
        #expect(session.apply(ifCurrent: newer) { changes.append("show new") })
        #expect(changes == ["show new"])
        session.begin() // Escape invalidates even a reveal that has not fired yet.
        #expect(!session.apply(ifCurrent: newer) { changes.append("revived") })
    }
}
