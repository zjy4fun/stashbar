import Foundation

struct StashItem: Identifiable, Codable, Equatable {
    enum Status: String, Codable, CaseIterable, Sendable {
        case active
        case done
    }

    let id: UUID
    var title: String
    var notes: String
    var link: String
    var imagePaths: [String]
    var status: Status
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        link: String = "",
        imagePaths: [String] = [],
        status: Status = .active,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.link = link
        self.imagePaths = imagePaths
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedNotes: String {
        notes.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedLink: String {
        link.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmpty: Bool {
        trimmedTitle.isEmpty && trimmedNotes.isEmpty && trimmedLink.isEmpty && imagePaths.isEmpty
    }

    var displayTitle: String {
        if !trimmedTitle.isEmpty { return trimmedTitle }
        if !trimmedNotes.isEmpty { return String(trimmedNotes.prefix(60)) }
        if !trimmedLink.isEmpty { return trimmedLink }
        return "Untitled stash"
    }
}
