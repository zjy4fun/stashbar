import AppKit
import SwiftUI

struct MainWindowFrameCalculator {
    static func centeredFrame(in visibleFrame: NSRect, contentSize: NSSize) -> NSRect {
        let width = min(contentSize.width, visibleFrame.width)
        let height = min(contentSize.height, visibleFrame.height)
        let originX = visibleFrame.origin.x + ((visibleFrame.width - width) / 2)
        let originY = visibleFrame.origin.y + ((visibleFrame.height - height) / 2)
        return NSRect(x: originX, y: originY, width: width, height: height)
    }
}

@MainActor
final class MainWindowController: NSWindowController, NSWindowDelegate {
    private let targetContentSize = NSSize(width: 1100, height: 760)

    init(store: StashStore) {
        let visibleFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1100, height: 760)
        let frame = MainWindowFrameCalculator.centeredFrame(in: visibleFrame, contentSize: targetContentSize)
        let window = NSWindow(
            contentRect: frame,
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "StashBar"
        window.minSize = NSSize(width: 920, height: 620)
        window.isReleasedWhenClosed = false
        window.center()
        window.setFrame(frame, display: true)
        window.contentViewController = NSHostingController(rootView: ContentView(store: store))
        super.init(window: window)
        self.window?.delegate = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func showCenteredWindow() {
        guard let window else { return }
        if let screen = window.screen ?? NSScreen.main {
            let frame = MainWindowFrameCalculator.centeredFrame(in: screen.visibleFrame, contentSize: targetContentSize)
            window.setFrame(frame, display: true, animate: true)
        }
        showWindow(nil)
        window.makeKeyAndOrderFront(nil)
    }
}
