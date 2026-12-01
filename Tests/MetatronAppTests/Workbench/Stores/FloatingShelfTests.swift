import AppKit
import Testing
@testable import Metatron

@MainActor struct FloatingShelfTests {
    @Test func closedShelvesReleaseTheirPanelsAndContent() {
        _ = NSApplication.shared
        for _ in 0..<20 {
            weak var panelReference: NSPanel?
            weak var contentReference: NSView?
            autoreleasepool {
                let panel = FloatingShelf.makePanel([URL(fileURLWithPath: "/tmp/shelf-test.png")])
                panelReference = panel
                contentReference = panel.contentView
                #expect(contentReference != nil)
                panel.close()
            }
            let contentReleased = contentReference == nil
            let panelReleased = panelReference == nil
            #expect(contentReleased)
            #expect(panelReleased)
        }
    }

    @Test func closingOneShelfDoesNotReleaseAnotherOpenShelf() {
        _ = NSApplication.shared
        weak var firstReference: NSPanel?
        weak var secondReference: NSPanel?
        autoreleasepool {
            let first = FloatingShelf.makePanel([])
            let second = FloatingShelf.makePanel([])
            firstReference = first
            secondReference = second
            first.close()
        }
        #expect(firstReference == nil)
        #expect(secondReference != nil)
        #expect(secondReference?.contentView != nil)
        autoreleasepool { secondReference?.close() }
        #expect(secondReference == nil)
    }
}
