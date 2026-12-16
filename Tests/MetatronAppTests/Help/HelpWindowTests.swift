import AppKit
import XCTest
@testable import Metatron

@MainActor final class HelpWindowTests: XCTestCase {
    func testBothLanguagesOpenAndReuseAHelpWindowWithContext() throws {
        _ = NSApplication.shared
        let settings = SettingsStore.shared
        let previous = settings.language
        let controller = HelpWindowController()
        defer { controller.window?.close(); settings.language = previous }
        for language in [AppLanguage.es, .en] {
            settings.language = language
            controller.show("start")
            let first = try XCTUnwrap(controller.window)
            XCTAssertTrue(first.isVisible)
            XCTAssertNotNil(first.contentView)
            XCTAssertEqual(first.title, language == .es ? "Ayuda de METATRON" : "METATRON Help")
            XCTAssertEqual(L("Save demo CSV…"), language == .es ? "Guardar CSV de ejemplo…" : "Save demo CSV…")
            controller.show("troubleshooting")
            XCTAssertTrue(controller.window === first)
            XCTAssertEqual(controller.selection.destination.articleID, "troubleshooting")
            first.close()
            controller.show("glossary")
            XCTAssertTrue(controller.window === first)
            XCTAssertTrue(first.isVisible)
            XCTAssertEqual(controller.selection.destination.articleID, "glossary")
        }
    }
}
