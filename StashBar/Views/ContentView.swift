import SwiftUI

struct ContentView: View {
    @ObservedObject var store: StashStore

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 16) {
                ComposerView(store: store)
                Divider()
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Saved items")
                            .font(.headline)
                        Spacer()
                        Picker("Scope", selection: $store.scope) {
                            ForEach(StashStore.Scope.allCases) { scope in
                                Text(scope.rawValue).tag(scope)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 240)
                    }

                    ItemListView(store: store)
                }
            }
            .padding(18)
            .frame(minWidth: 360)
        } detail: {
            ItemDetailView(store: store)
                .frame(minWidth: 500)
        }
        .navigationSplitViewStyle(.balanced)
        .alert("Something went wrong", isPresented: Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "Unknown error")
        }
    }
}
