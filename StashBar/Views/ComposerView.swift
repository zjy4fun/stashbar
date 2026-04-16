import AppKit
import SwiftUI

struct ComposerView: View {
    @ObservedObject var store: StashStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quick stash")
                        .font(.title3.weight(.semibold))
                    Text("Drop in a thought, a link, or a few images, then clear it later.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Label("\(store.activeCount) open", systemImage: "tray.full.fill")
                    .foregroundStyle(store.activeCount > 0 ? .primary : .secondary)
            }

            TextField("Short title (optional)", text: $store.draft.title)
                .textFieldStyle(.roundedBorder)

            TextEditor(text: $store.draft.notes)
                .font(.body)
                .frame(minHeight: 92)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(nsColor: .textBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
                )

            TextField("Link (optional)", text: $store.draft.link)
                .textFieldStyle(.roundedBorder)

            if !store.draft.importedImageURLs.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(store.draft.importedImageURLs, id: \.self) { url in
                            VStack(alignment: .leading, spacing: 6) {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.secondary.opacity(0.12))
                                }
                                .frame(width: 88, height: 88)
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                                Text(url.lastPathComponent)
                                    .font(.caption2)
                                    .lineLimit(1)
                            }
                            .frame(width: 88)
                        }
                    }
                }
                .frame(height: 120)
            }

            HStack {
                Button {
                    let panel = NSOpenPanel()
                    panel.allowedContentTypes = [.image]
                    panel.allowsMultipleSelection = true
                    panel.canChooseDirectories = false
                    panel.canCreateDirectories = false
                    if panel.runModal() == .OK {
                        store.draft.importedImageURLs.append(contentsOf: panel.urls)
                    }
                } label: {
                    Label("Add Images", systemImage: "photo.on.rectangle")
                }

                Toggle("Launch at Login", isOn: Binding(
                    get: { store.launchAtLoginEnabled },
                    set: { newValue in
                        try? store.setLaunchAtLoginEnabled(newValue)
                    }
                ))
                .toggleStyle(.switch)
                .controlSize(.small)
                .fixedSize()

                Button("Clear") {
                    store.draft.reset()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Spacer()

                Button {
                    store.saveDraft()
                } label: {
                    Label("Save to Stash", systemImage: "square.and.arrow.down")
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(!store.draft.canSave)
            }
        }
    }
}
