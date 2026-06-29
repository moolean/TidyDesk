import Foundation
import Testing
@testable import TidyDeskCore

@Suite("File Scanner")
struct FileScannerTests {
    @Test
    func scannerClassifiesCommonFileTypes() throws {
        let root = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }

        try write("Screenshot 2026-06-30 at 10.00.00.png", size: 10, in: root)
        try write("photo.jpg", size: 10, in: root)
        try write("report.pdf", size: 10, in: root)
        try write("archive.zip", size: 10, in: root)
        try write("training-data.jsonl", size: 10, in: root)
        try write("huge-training-data.jsonl", size: 501 * 1_024 * 1_024, in: root)
        try write("deck.pptx", size: 10, in: root)
        try write("installer.dmg", size: 10, in: root)
        try write("movie.mov", size: 501 * 1_024 * 1_024, in: root)
        try write(".hidden.txt", size: 10, in: root)
        try write("active.crdownload", size: 10, in: root)

        let scanner = FileScanner(largeFileThreshold: 500 * 1_024 * 1_024)
        let files = try scanner.scan(directory: root)
        let categoriesByName = Dictionary(uniqueKeysWithValues: files.map { ($0.name, $0.category) })

        #expect(categoriesByName["Screenshot 2026-06-30 at 10.00.00.png"] == .screenshot)
        #expect(categoriesByName["photo.jpg"] == .image)
        #expect(categoriesByName["report.pdf"] == .document)
        #expect(categoriesByName["archive.zip"] == .compressedArchive)
        #expect(categoriesByName["training-data.jsonl"] == .trainingData)
        #expect(categoriesByName["deck.pptx"] == .presentation)
        #expect(categoriesByName["installer.dmg"] == .installer)
        #expect(categoriesByName["huge-training-data.jsonl"] == .trainingData)
        #expect(files.first { $0.name == "huge-training-data.jsonl" }?.isLargeFile == true)
        #expect(categoriesByName["movie.mov"] == .other)
        #expect(files.first { $0.name == "movie.mov" }?.isLargeFile == true)
        #expect(categoriesByName[".hidden.txt"] == nil)
        #expect(categoriesByName["active.crdownload"] == nil)
    }

    private func makeTemporaryDirectory() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("TidyDeskTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    private func write(_ name: String, size: Int, in directory: URL) throws {
        let url = directory.appendingPathComponent(name)
        let data = Data(repeating: 1, count: size)
        try data.write(to: url)
    }
}
