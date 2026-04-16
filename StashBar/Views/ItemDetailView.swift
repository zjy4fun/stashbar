import AppKit
import SwiftUI

struct ItemDetailView: View {
    @ObservedObject var store: StashStore

    var body: some View {
        if let item = store.selectedItem {
            DetailEditor(store: store, item: item)
                .padding(24)
        } else {
            ContentUnavailableView(
                "Nothing selected",
                systemImage: "tray",
                description: Text("Choose an item on the left or add a new stash item.")
            )
        }
    }
}

private struct DetailEditor: View {
    @ObservedObject var store: StashStore
    @State private var title: String
    @State private var notes: String
    @State private var link: String

    init(store: StashStore, item: StashItem) {
        self.store = store
        _title = State(initialValue: item.title)
        _notes = State(initialValue: item.notes)
        _link = State(initialValue: item.link)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Stash item")
                            .font(.largeTitle.weight(.semibold))
                        Text(store.selectedItem?.createdAt.formatted(date: .complete, time: .shortened) ?? "")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack {
                        if store.selectedItem?.status == .active {
                            Button("Mark Done") { store.markSelectedItemDone() }
                        } else {
                            Button("Restore") { store.restoreSelectedItem() }
                        }

                        Button("Delete", role: .destructive) { store.deleteSelectedItem() }
                    }
                }

                Group {
                    TextField("Title", text: $title)
                        .textFieldStyle(.roundedBorder)
                    TextEditor(text: $notes)
                        .frame(minHeight: 200)
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(nsColor: .textBackgroundColor))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
                        )
                    TextField("Link", text: $link)
                        .textFieldStyle(.roundedBorder)
                }

                if let current = store.selectedItem, !current.imagePaths.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Images")
                            .font(.headline)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                            ForEach(current.imagePaths, id: \.self) { imagePath in
                                VStack(alignment: .leading, spacing: 8) {
                                    AsyncImage(url: store.imageURL(for: imagePath)) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.secondary.opacity(0.12))
                                    }
                                    .frame(height: 150)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))

                                    HStack {
                                        Text(imagePath)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                        Spacer()
                                        Button(role: .destructive) {
                                            if let id = store.selectedItem?.id {
                                                store.removeImage(imagePath, from: id)
                                            }
                                        } label: {
                                            Image(systemName: "trash")
                                        }
                                        .buttonStyle(.borderless)
                                    }
                                }
                            }
                        }
                    }
                }

                HStack {
                    Button {
                        let panel = NSOpenPanel()
                        panel.allowedContentTypes = [.image]
                        panel.allowsMultipleSelection = true
                        if panel.runModal() == .OK {
                            store.addImagesToSelectedItem(from: panel.urls)
                        }
                    } label: {
                        Label("Add Images", systemImage: "photo.badge.plus")
                    }

                    if let current = store.selectedItem, !current.trimmedLink.isEmpty {
                        Button {
                            store.open(current.trimmedLink)
                        } label: {
                            Label("Open Link", systemImage: "arrow.up.forward.square")
                        }
                    }

                    Spacer()

                    Button("Save Changes") {
                        store.updateSelectedItem(title: title, notes: notes, link: link)
                    }
                    .keyboardShortcut("s", modifiers: [.command])
                }
            }
        }
        .onChange(of: store.selectedItem?.id) { _, _ in
            if let item = store.selectedItem {
                title = item.title
                notes = item.notes
                link = item.link
            }
        }
    }
}
