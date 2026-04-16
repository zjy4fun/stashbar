import SwiftUI

@main
struct StashBarApp: App {
    @StateObject private var store = StashStore()

    var body: some Scene {
        MenuBarExtra {
            ContentView(store: store)
                .frame(minWidth: 980, idealWidth: 1100, minHeight: 680, idealHeight: 760)
        } label: {
            Label {
                Text(store.menuBarCountLabel)
                    .monospacedDigit()
            } icon: {
                Image(systemName: store.activeCount > 0 ? "tray.full.fill" : "tray.full")
            }
        }
        .menuBarExtraStyle(.window)
    }
}
