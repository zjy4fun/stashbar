import Foundation
import Testing
@testable import StashBar

struct StashRepositoryTests {
    @Test func savesAndLoadsItems() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let repository = StashRepository(baseDirectoryURL: directory)
        let item = StashItem(title: "Idea", notes: "Remember this", link: "https://example.com", imagePaths: ["a.png"])

        try repository.saveItems([item])
        let loaded = try repository.loadItems()

        #expect(loaded.count == 1)
        #expect(loaded[0].id == item.id)
        #expect(loaded[0].title == item.title)
        #expect(loaded[0].notes == item.notes)
        #expect(loaded[0].link == item.link)
        #expect(loaded[0].imagePaths == item.imagePaths)
        #expect(loaded[0].status == item.status)
    }

    @Test func importsImagesIntoManagedDirectory() throws {
        let tempRoot = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let sourceDirectory = tempRoot.appendingPathComponent("source", isDirectory: true)
        try FileManager.default.createDirectory(at: sourceDirectory, withIntermediateDirectories: true)

        let sourceFile = sourceDirectory.appendingPathComponent("sample.png")
        try Data([0x89, 0x50, 0x4E, 0x47]).write(to: sourceFile)

        let repository = StashRepository(baseDirectoryURL: tempRoot.appendingPathComponent("store", isDirectory: true))
        let imported = try repository.importImages(from: [sourceFile])

        #expect(imported.count == 1)
        #expect(FileManager.default.fileExists(atPath: repository.imageURL(for: imported[0]).path()))
    }
}
