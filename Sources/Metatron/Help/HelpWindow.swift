import AppKit
import SwiftUI
import UniformTypeIdentifiers

final class HelpSelection: ObservableObject {
    @Published var destination = HelpDestination("start")
    @Published var query = ""

    func navigate(_ destination: HelpDestination, in book: HelpBook) {
        guard book.contains(destination) else { return }
        query = ""
        self.destination = destination
    }
}

final class HelpWindowController {
    static let shared = HelpWindowController()
    let selection = HelpSelection()
    private(set) var window: NSWindow?

    func show(_ topic: String = "start") {
        guard let book = HelpCatalog.book(for: SettingsStore.shared.language) else {
            let alert = NSAlert()
            alert.messageText = L("Help is unavailable")
            alert.informativeText = L("The help files are missing. Reinstall the complete METATRON application.")
            alert.runModal()
            return
        }
        selection.navigate(HelpDestination(topic), in: book)
        if window == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1040, height: 740),
                                  styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            window.minSize = NSSize(width: 800, height: 540)
            window.isReleasedWhenClosed = false
            window.setFrameAutosaveName("MetatronHelp")
            window.contentView = NSHostingView(rootView: HelpView(selection: selection))
            window.center()
            self.window = window
        }
        window?.title = book.title
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

struct HelpButton: View {
    let topic: String
    var body: some View {
        Button { HelpWindowController.shared.show(topic) } label: {
            Label(L("Help"), systemImage: "questionmark.circle")
        }
        .help(L("Open help for this section"))
        .accessibilityLabel(L("Open help for this section"))
    }
}

/// The sample is written only after the user chooses a destination in the save panel.
enum HelpDemo {
    static func saveCSV() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "demostracion.csv"
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try HelpCatalog.demoCSV().write(to: url, options: .atomic) }
        catch {
            let alert = NSAlert(error: error)
            alert.runModal()
        }
    }
}
