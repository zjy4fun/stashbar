import SwiftUI

struct ItemListView: View {
    @ObservedObject var store: StashStore

    var body: some View {
        List(selection: $store.selectedItemID) {
            ForEach(store.filteredItems) { item in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        Text(item.displayTitle)
                            .font(.headline)
                            .lineLimit(2)
                        Spacer(minLength: 12)
                        Text(item.status == .active ? "Open" : "Done")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(item.status == .active ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.12))
                            .clipShape(Capsule())
                    }

                    if !item.trimmedNotes.isEmpty {
                        Text(item.trimmedNotes)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    } else if !item.trimmedLink.isEmpty {
                        Text(item.trimmedLink)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    HStack(spacing: 12) {
                        Label(item.createdAt.formatted(date: .abbreviated, time: .shortened), systemImage: "clock")
                        if !item.imagePaths.isEmpty {
                            Label("\(item.imagePaths.count)", systemImage: "photo")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
                .tag(item.id)
            }
        }
        .listStyle(.inset)
    }
}
