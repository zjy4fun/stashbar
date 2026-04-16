import Foundation

struct StashRepository {
    private let fileManager: FileManager
    private let dataFileURL: URL
    private let imagesDirectoryURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        fileManager: FileManager = .default,
        baseDirectoryURL: URL? = nil
    ) {
        self.fileManager = fileManager

        let rootURL = baseDirectoryURL ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("StashBar", isDirectory: true)

        dataFileURL = rootURL.appendingPathComponent("stash-items.json")
        imagesDirectoryURL = rootURL.appendingPathComponent("Images", isDirectory: true)

        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadItems() throws -> [StashItem] {
        try ensureDirectories()
        guard fileManager.fileExists(atPath: dataFileURL.path()) else {
            return []
        }

        let data = try Data(contentsOf: dataFileURL)
        return try decoder.decode([StashItem].self, from: data)
    }

    func saveItems(_ items: [StashItem]) throws {
        try ensureDirectories()
        let data = try encoder.encode(items)
        try data.write(to: dataFileURL, options: .atomic)
    }

    func importImages(from sourceURLs: [URL]) throws -> [String] {
        try ensureDirectories()
        return try sourceURLs.map { sourceURL in
            let ext = sourceURL.pathExtension.isEmpty ? "img" : sourceURL.pathExtension
            let destinationName = "\(UUID().uuidString).\(ext)"
            let destinationURL = imagesDirectoryURL.appendingPathComponent(destinationName)

            if fileManager.fileExists(atPath: destinationURL.path()) {
                try fileManager.removeItem(at: destinationURL)
            }
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
            return destinationName
        }
    }

    func removeImages(named imagePaths: [String]) {
        for path in imagePaths {
            let url = imagesDirectoryURL.appendingPathComponent(path)
            try? fileManager.removeItem(at: url)
        }
    }

    func imageURL(for relativePath: String) -> URL {
        imagesDirectoryURL.appendingPathComponent(relativePath)
    }

    private func ensureDirectories() throws {
        let rootURL = dataFileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: rootURL.path()) {
            try fileManager.createDirectory(at: rootURL, withIntermediateDirectories: true)
        }
        if !fileManager.fileExists(atPath: imagesDirectoryURL.path()) {
            try fileManager.createDirectory(at: imagesDirectoryURL, withIntermediateDirectories: true)
        }
    }
}
