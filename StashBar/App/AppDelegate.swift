import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = StashStore()
    private var mainWindowController: MainWindowController?
    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let mainWindowController = MainWindowController(store: store)
        self.mainWindowController = mainWindowController
        statusItemController = StatusItemController(store: store) { [weak self] in
            self?.showMainWindow()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMainWindow()
        return false
    }

    private func showMainWindow() {
        guard let mainWindowController else { return }
        mainWindowController.showCenteredWindow()
        NSApp.activate(ignoringOtherApps: true)
    }
}
