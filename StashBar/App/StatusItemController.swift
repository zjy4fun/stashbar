import AppKit
import Combine

@MainActor
final class StatusItemController {
    private let statusItem: NSStatusItem
    private var cancellable: AnyCancellable?
    private let store: StashStore
    private let onClick: () -> Void

    init(store: StashStore, onClick: @escaping () -> Void) {
        self.store = store
        self.onClick = onClick
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.target = self
            button.action = #selector(handleClick)
            button.sendAction(on: [.leftMouseUp])
            button.imagePosition = .imageLeading
            button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)
            button.appearsDisabled = false
        }

        updateAppearance()
        cancellable = store.$items
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateAppearance()
            }
    }

    @objc private func handleClick() {
        onClick()
    }

    private func updateAppearance() {
        guard let button = statusItem.button else { return }
        let imageName = store.activeCount > 0 ? "tray.full.fill" : "tray.full"
        button.image = NSImage(systemSymbolName: imageName, accessibilityDescription: "StashBar")
        button.title = " \(store.menuBarCountLabel)"
    }
}
