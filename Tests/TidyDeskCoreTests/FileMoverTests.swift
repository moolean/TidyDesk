import Foundation
import Testing
@testable import TidyDeskCore

@Suite("File Mover")
struct FileMoverTests {
    @Test
    func moveAvoidsOverwritingExistingDestination() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("TidyDeskMoveTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let source = root.appendingPathComponent("photo.jpg")
        let destinationDirectory = root.appendingPathComponent("Images", isDirectory: true)
        let destination = destinationDirectory.appendingPathComponent("photo.jpg")
        try FileManager.default.createDirectory(at: destinationDirectory, withIntermediateDirectories: true)
        try Data("source".utf8).write(to: source)
        try Data("existing".utf8).write(to: destination)

        let file = FileItem(
            url: source,
            name: "photo.jpg",
            fileExtension: "jpg",
            size: 6,
            creationDate: Date(),
            modificationDate: Date(),
            category: .image
        )
        let item = TidyPlanItem(file: file, destinationURL: destination, note: "Ready", isMoveable: true)

        let entry = FileMover().move(item: item)

        #expect(entry.status == .moved)
        #expect(entry.destination?.lastPathComponent == "photo-1.jpg")
        #expect(FileManager.default.fileExists(atPath: destination.path))
        #expect(FileManager.default.fileExists(atPath: destinationDirectory.appendingPathComponent("photo-1.jpg").path))
        #expect(!FileManager.default.fileExists(atPath: source.path))
    }

    @Test
    func restoreMovesFileBackAndAvoidsOverwritingOriginalPath() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("TidyDeskRestoreTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let original = root.appendingPathComponent("report.pdf")
        let organizedDirectory = root.appendingPathComponent("Documents", isDirectory: true)
        let organized = organizedDirectory.appendingPathComponent("report.pdf")
        try FileManager.default.createDirectory(at: organizedDirectory, withIntermediateDirectories: true)
        try Data("organized".utf8).write(to: organized)
        try Data("new original occupant".utf8).write(to: original)

        let movedEntry = TidyHistoryEntry(
            source: original,
            destination: organized,
            status: .moved,
            message: "Moved"
        )

        let restoreEntries = FileMover().restore(entries: [movedEntry])

        #expect(restoreEntries.count == 1)
        #expect(restoreEntries[0].status == .restored)
        #expect(restoreEntries[0].destination?.lastPathComponent == "report-restored-1.pdf")
        #expect(FileManager.default.fileExists(atPath: original.path))
        #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent("report-restored-1.pdf").path))
        #expect(!FileManager.default.fileExists(atPath: organized.path))
    }
}
