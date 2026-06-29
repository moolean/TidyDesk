import Foundation
import Testing
@testable import TidyDeskCore

@Suite("Rule Engine")
struct RuleEngineTests {
    @Test
    func disabledRuleDoesNotCreateMoveablePlanItem() {
        let file = makeFile(name: "photo.jpg", category: .image)
        let rules = [
            TidyRule(category: .image, enabled: false, destinationURL: URL(fileURLWithPath: "/tmp/images"))
        ]

        let plan = RuleEngine().makePlan(files: [file], rules: rules)

        #expect(plan.items.count == 1)
        #expect(plan.items[0].isMoveable == false)
        #expect(plan.items[0].destinationURL == nil)
    }

    @Test
    func installerAndLargeFilesAreReviewOnly() {
        let installer = makeFile(name: "tool.dmg", category: .installer)
        let large = makeFile(name: "video.mov", category: .largeFile)

        let plan = RuleEngine().makePlan(files: [installer, large], rules: DefaultLocations.defaultRules)

        #expect(plan.items.count == 2)
        #expect(plan.items.allSatisfy { !$0.isMoveable })
    }

    @Test
    func archiveCategoriesDefaultToDocumentsDestinations() {
        let trainingDataRule = DefaultLocations.defaultRules.first { $0.category == .trainingData }
        let presentationRule = DefaultLocations.defaultRules.first { $0.category == .presentation }
        let compressedArchiveRule = DefaultLocations.defaultRules.first { $0.category == .compressedArchive }
        let archiveRule = DefaultLocations.defaultRules.first { $0.category == .archive }

        let documentsPath = DefaultLocations.documents.standardizedFileURL.path

        #expect(trainingDataRule?.destinationURL.standardizedFileURL.path.hasPrefix(documentsPath) == true)
        #expect(presentationRule?.destinationURL.standardizedFileURL.path.hasPrefix(documentsPath) == true)
        #expect(compressedArchiveRule?.destinationURL.standardizedFileURL.path.hasPrefix(documentsPath) == true)
        #expect(archiveRule?.destinationURL.standardizedFileURL.path.hasPrefix(documentsPath) == true)
    }

    @Test
    func extensionRulesCanBeEditedForClassification() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("TidyDeskRuleTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let source = root.appendingPathComponent("custom.dataset")
        try Data("{}".utf8).write(to: source)

        let rules = [
            TidyRule(
                category: .trainingData,
                enabled: true,
                destinationURL: URL(fileURLWithPath: "/tmp/training"),
                extensions: ["dataset"]
            )
        ]
        let files = try FileScanner().scan(directory: root, rules: rules)

        #expect(files.first?.category == .trainingData)
    }

    private func makeFile(name: String, category: FileCategory) -> FileItem {
        FileItem(
            url: URL(fileURLWithPath: "/tmp/\(name)"),
            name: name,
            fileExtension: URL(fileURLWithPath: name).pathExtension,
            size: 10,
            creationDate: Date(),
            modificationDate: Date(),
            category: category
        )
    }
}
