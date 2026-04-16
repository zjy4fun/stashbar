import Foundation

struct StashDraft: Equatable {
    var title: String = ""
    var notes: String = ""
    var link: String = ""
    var importedImageURLs: [URL] = []

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !link.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !importedImageURLs.isEmpty
    }

    mutating func reset() {
        title = ""
        notes = ""
        link = ""
        importedImageURLs = []
    }
}
