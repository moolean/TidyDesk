import Foundation
import SwiftUI
import TidyDeskCore

@MainActor
final class TidyStore: ObservableObject {
    @Published var scanDirectories: [URL]
    @Published var rules: [TidyRule]
    @Published var files: [FileItem] = []
    @Published var plan = TidyPlan(items: [])
    @Published var history: [TidyHistoryEntry]
    @Published var selectedPlanItemIDs = Set<UUID>()
    @Published var isScanning = false
    @Published var isOrganizing = false
    @Published var isRestoring = false
    @Published var hasScanned = false
    @Published var lastError: String?

    private let ruleEngine = RuleEngine()
    private let persistence = TidyPersistence()

    init() {
        let snapshot = persistence.load()
        scanDirectories = snapshot.scanDirectories
        rules = snapshot.rules
        history = snapshot.history
    }

    var todayCount: Int {
        files.filter(\.isToday).count
    }

    var installerCount: Int {
        files.filter { $0.category == .installer }.count
    }

    var largeFileCount: Int {
        files.filter(\.isLargeFile).count
    }

    var isBusy: Bool {
        isScanning || isOrganizing || isRestoring
    }

    var hasSelectedMoveableItems: Bool {
        !isBusy && plan.items.contains { selectedPlanItemIDs.contains($0.id) && $0.isMoveable }
    }

    var selectedMoveableItems: [TidyPlanItem] {
        plan.items.filter { selectedPlanItemIDs.contains($0.id) && $0.isMoveable }
    }

    var lastUndoableBatch: [TidyHistoryEntry] {
        guard let batchID = history.first(where: \.canUndoMove)?.batchID else {
            return []
        }
        return history.filter { $0.batchID == batchID && $0.canUndoMove }
    }

    var canUndoLastOrganize: Bool {
        !isBusy && !lastUndoableBatch.isEmpty
    }

    func scan() {
        guard !isScanning else {
            return
        }

        let directories = scanDirectories
        let activeRules = rules
        isScanning = true
        lastError = nil

        Task {
            let result = await Task.detached {
                FileScanner().scanBestEffort(directories: directories, rules: activeRules)
            }.value

            files = result.files
            plan = ruleEngine.makePlan(files: result.files, rules: rules)
            selectedPlanItemIDs = Set(plan.moveableItems.map(\.id))
            hasScanned = true

            if result.errors.isEmpty {
                lastError = nil
            } else {
                let failedFolders = result.errors.keys.map(\.lastPathComponent).sorted().joined(separator: ", ")
                lastError = "TidyDesk could not scan: \(failedFolders). Re-select folders in Settings if macOS needs permission."
            }

            isScanning = false
        }
    }

    func organizeSelected() {
        let selected = selectedMoveableItems
        guard !selected.isEmpty, !isOrganizing else {
            return
        }

        isOrganizing = true
        lastError = nil

        Task {
            let batchID = UUID()
            let entries = await Task.detached {
                FileMover().move(items: selected, batchID: batchID)
            }.value

            history.insert(contentsOf: entries, at: 0)
            persistence.save(scanDirectories: scanDirectories, rules: rules, history: history)
            isOrganizing = false
            scan()
        }
    }

    func undoLastOrganize() {
        let entries = lastUndoableBatch
        guard !entries.isEmpty, !isRestoring else {
            return
        }

        isRestoring = true
        lastError = nil

        Task {
            let restoreBatchID = UUID()
            let restoredEntries = await Task.detached {
                FileMover().restore(entries: entries, batchID: restoreBatchID)
            }.value

            history.insert(contentsOf: restoredEntries, at: 0)
            persistence.save(scanDirectories: scanDirectories, rules: rules, history: history)
            isRestoring = false
            scan()
        }
    }

    func updateRule(_ rule: TidyRule) {
        if let index = rules.firstIndex(where: { $0.category == rule.category }) {
            rules[index] = rule
        } else {
            rules.append(rule)
        }
        persistence.save(scanDirectories: scanDirectories, rules: rules, history: history)
        scan()
    }

    func setRuleEnabled(category: FileCategory, enabled: Bool) {
        guard let rule = rules.first(where: { $0.category == category }) else {
            return
        }
        updateRule(TidyRule(category: rule.category, enabled: enabled, destinationURL: rule.destinationURL, extensions: rule.extensions))
    }

    func setRuleDestination(category: FileCategory, destinationURL: URL) {
        guard let rule = rules.first(where: { $0.category == category }) else {
            return
        }
        updateRule(TidyRule(category: rule.category, enabled: rule.enabled, destinationURL: destinationURL, extensions: rule.extensions))
    }

    func setRuleExtensions(category: FileCategory, extensionsText: String) {
        guard let rule = rules.first(where: { $0.category == category }) else {
            return
        }

        let extensions = extensionsText
            .split { character in
                character == "," || character == " " || character == "\n" || character == "\t"
            }
            .map { String($0).lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".")) }
            .filter { !$0.isEmpty }

        updateRule(TidyRule(category: rule.category, enabled: rule.enabled, destinationURL: rule.destinationURL, extensions: extensions))
    }

    func addScanDirectory(_ url: URL) {
        guard !scanDirectories.contains(url) else {
            return
        }
        scanDirectories.append(url)
        persistence.save(scanDirectories: scanDirectories, rules: rules, history: history)
        scan()
    }

    func removeScanDirectory(_ url: URL) {
        scanDirectories.removeAll { $0 == url }
        persistence.save(scanDirectories: scanDirectories, rules: rules, history: history)
        scan()
    }

    func resetDefaults() {
        scanDirectories = DefaultLocations.defaultScanDirectories
        rules = DefaultLocations.defaultRules
        selectedPlanItemIDs.removeAll()
        persistence.save(scanDirectories: scanDirectories, rules: rules, history: history)
        scan()
    }
}

private struct TidyPersistence {
    private struct Snapshot: Codable {
        var scanDirectories: [URL]
        var rules: [TidyRule]
        var history: [TidyHistoryEntry]
    }

    private var fileURL: URL {
        let directory = FileManager.default
            .homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/TidyDesk", isDirectory: true)
        return directory.appendingPathComponent("TidyDesk.json")
    }

    func load() -> (scanDirectories: [URL], rules: [TidyRule], history: [TidyHistoryEntry]) {
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else {
            return (
                DefaultLocations.defaultScanDirectories,
                DefaultLocations.defaultRules,
                []
            )
        }

        return (
            snapshot.scanDirectories.isEmpty ? DefaultLocations.defaultScanDirectories : snapshot.scanDirectories,
            migrateRules(snapshot.rules),
            snapshot.history
        )
    }

    func save(scanDirectories: [URL], rules: [TidyRule], history: [TidyHistoryEntry]) {
        do {
            let directory = fileURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let snapshot = Snapshot(scanDirectories: scanDirectories, rules: rules, history: Array(history.prefix(150)))
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            assertionFailure("Unable to save TidyDesk settings: \(error.localizedDescription)")
        }
    }

    private func migrateRules(_ loadedRules: [TidyRule]) -> [TidyRule] {
        guard !loadedRules.isEmpty else {
            return DefaultLocations.defaultRules
        }

        var rulesByCategory = Dictionary(uniqueKeysWithValues: loadedRules.map { ($0.category, $0) })

        for defaultRule in DefaultLocations.defaultRules {
            if let existingRule = rulesByCategory[defaultRule.category] {
                rulesByCategory[defaultRule.category] = migrateRule(existingRule, defaultRule: defaultRule)
            } else {
                rulesByCategory[defaultRule.category] = defaultRule
            }
        }

        return DefaultLocations.defaultRules.compactMap { rulesByCategory[$0.category] }
    }

    private func migrateRule(_ rule: TidyRule, defaultRule: TidyRule) -> TidyRule {
        let oldArchivePath = DefaultLocations.downloads.appendingPathComponent("TidyDesk Archives", isDirectory: true).standardizedFileURL.path
        let currentPath = rule.destinationURL.standardizedFileURL.path

        if rule.category == .archive, currentPath == oldArchivePath {
            return defaultRule
        }

        if rule.extensions.isEmpty, !defaultRule.extensions.isEmpty {
            return TidyRule(
                category: rule.category,
                enabled: rule.enabled,
                destinationURL: rule.destinationURL,
                extensions: defaultRule.extensions
            )
        }

        return rule
    }
}
