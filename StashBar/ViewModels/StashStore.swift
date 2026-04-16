import AppKit
import Foundation

@MainActor
final class StashStore: ObservableObject {
    enum Scope: String, CaseIterable, Identifiable {
        case active = "Active"
        case done = "Done"
        case all = "All"

        var id: String { rawValue }
    }

    @Published private(set) var items: [StashItem] = []
    @Published var selectedItemID: UUID?
    @Published var scope: Scope = .active
    @Published var draft = StashDraft()
    @Published var errorMessage: String?
    @Published private(set) var launchAtLoginEnabled: Bool

    private let repository: StashRepository
    private let launchAtLoginController: LaunchAtLoginControlling

    init(
        repository: StashRepository = StashRepository(),
        launchAtLoginController: LaunchAtLoginControlling = LaunchAtLoginController()
    ) {
        self.repository = repository
        self.launchAtLoginController = launchAtLoginController
        self.launchAtLoginEnabled = launchAtLoginController.isEnabled
        load()
    }

    var activeCount: Int {
        items.filter { $0.status == .active }.count
    }

    var menuBarCountLabel: String {
        if activeCount > 99 { return "99+" }
        return String(activeCount)
    }

    var filteredItems: [StashItem] {
        let base: [StashItem]
        switch scope {
        case .active:
            base = items.filter { $0.status == .active }
        case .done:
            base = items.filter { $0.status == .done }
        case .all:
            base = items
        }

        return base.sorted { lhs, rhs in
            if lhs.status != rhs.status {
                return lhs.status == .active
            }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    var selectedItem: StashItem? {
        get { items.first(where: { $0.id == selectedItemID }) }
        set {
            selectedItemID = newValue?.id
        }
    }

    func load() {
        do {
            items = try repository.loadItems()
            if selectedItemID == nil {
                selectedItemID = filteredItems.first?.id ?? items.first?.id
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveDraft() {
        guard draft.canSave else { return }
        do {
            let importedImages = try repository.importImages(from: draft.importedImageURLs)
            let item = StashItem(
                title: draft.title,
                notes: draft.notes,
                link: normalizeLink(draft.link),
                imagePaths: importedImages,
                status: .active
            )
            items.insert(item, at: 0)
            try persistItems(selecting: item.id)
            draft.reset()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateSelectedItem(title: String, notes: String, link: String) {
        guard var item = selectedItem else { return }
        item.title = title
        item.notes = notes
        item.link = normalizeLink(link)
        item.updatedAt = .now
        replace(item)
    }

    func addImagesToSelectedItem(from urls: [URL]) {
        guard var item = selectedItem else { return }
        do {
            let newImagePaths = try repository.importImages(from: urls)
            item.imagePaths.append(contentsOf: newImagePaths)
            item.updatedAt = .now
            replace(item)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func removeImage(_ imagePath: String, from itemID: UUID) {
        guard var item = items.first(where: { $0.id == itemID }) else { return }
        item.imagePaths.removeAll { $0 == imagePath }
        item.updatedAt = .now
        repository.removeImages(named: [imagePath])
        replace(item)
    }

    func markSelectedItemDone() {
        updateSelectedStatus(.done)
    }

    func restoreSelectedItem() {
        updateSelectedStatus(.active)
    }

    func deleteSelectedItem() {
        guard let selectedItem else { return }
        repository.removeImages(named: selectedItem.imagePaths)
        items.removeAll { $0.id == selectedItem.id }
        do {
            try persistItems(selecting: filteredItems.first?.id ?? items.first?.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func imageURL(for relativePath: String) -> URL {
        repository.imageURL(for: relativePath)
    }

    func open(_ link: String) {
        guard let url = URL(string: link) else { return }
        NSWorkspace.shared.open(url)
    }

    func setLaunchAtLoginEnabled(_ enabled: Bool) throws {
        do {
            try launchAtLoginController.setEnabled(enabled)
            launchAtLoginEnabled = launchAtLoginController.isEnabled
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }

    private func replace(_ item: StashItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index] = item
        do {
            try persistItems(selecting: item.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateSelectedStatus(_ status: StashItem.Status) {
        guard var item = selectedItem else { return }
        item.status = status
        item.updatedAt = .now
        replace(item)

        if scope == .active && status == .done {
            selectedItemID = filteredItems.first?.id
        }
    }

    private func persistItems(selecting id: UUID?) throws {
        try repository.saveItems(items)
        selectedItemID = id
    }

    private func normalizeLink(_ rawLink: String) -> String {
        let trimmed = rawLink.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        if trimmed.contains("://") {
            return trimmed
        }
        return "https://\(trimmed)"
    }
}
