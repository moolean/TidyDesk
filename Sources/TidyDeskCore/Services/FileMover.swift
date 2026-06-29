import Foundation

public struct FileMover {
    public var fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func move(items: [TidyPlanItem], batchID: UUID = UUID()) -> [TidyHistoryEntry] {
        items.map { item in
            move(item: item, batchID: batchID)
        }
    }

    public func move(item: TidyPlanItem, batchID: UUID = UUID()) -> TidyHistoryEntry {
        guard item.isMoveable, let destinationURL = item.destinationURL else {
            return TidyHistoryEntry(
                batchID: batchID,
                source: item.file.url,
                destination: item.destinationURL,
                status: .skipped,
                message: item.note
            )
        }

        do {
            let destinationDirectory = destinationURL.deletingLastPathComponent()
            try fileManager.createDirectory(at: destinationDirectory, withIntermediateDirectories: true)
            let finalURL = availableURL(for: destinationURL)
            try fileManager.moveItem(at: item.file.url, to: finalURL)
            return TidyHistoryEntry(
                batchID: batchID,
                source: item.file.url,
                destination: finalURL,
                status: .moved,
                message: "Moved to \(finalURL.path)"
            )
        } catch {
            return TidyHistoryEntry(
                batchID: batchID,
                source: item.file.url,
                destination: destinationURL,
                status: .failed,
                message: error.localizedDescription
            )
        }
    }

    public func restore(entries: [TidyHistoryEntry], batchID: UUID = UUID()) -> [TidyHistoryEntry] {
        entries.compactMap { entry in
            guard entry.canUndoMove, let movedURL = entry.destination else {
                return nil
            }
            return restore(entry: entry, movedURL: movedURL, batchID: batchID)
        }
    }

    private func restore(entry: TidyHistoryEntry, movedURL: URL, batchID: UUID) -> TidyHistoryEntry {
        do {
            let originalDirectory = entry.source.deletingLastPathComponent()
            try fileManager.createDirectory(at: originalDirectory, withIntermediateDirectories: true)
            let restoredURL = availableRestoredURL(for: entry.source)
            try fileManager.moveItem(at: movedURL, to: restoredURL)
            return TidyHistoryEntry(
                batchID: batchID,
                source: movedURL,
                destination: restoredURL,
                status: .restored,
                message: "Restored to \(restoredURL.path)"
            )
        } catch {
            return TidyHistoryEntry(
                batchID: batchID,
                source: movedURL,
                destination: entry.source,
                status: .failed,
                message: "Could not restore \(entry.source.lastPathComponent): \(error.localizedDescription)"
            )
        }
    }

    public func availableURL(for url: URL) -> URL {
        guard fileManager.fileExists(atPath: url.path) else {
            return url
        }

        let directory = url.deletingLastPathComponent()
        let baseName = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension

        var counter = 1
        while true {
            let candidateName = ext.isEmpty ? "\(baseName)-\(counter)" : "\(baseName)-\(counter).\(ext)"
            let candidate = directory.appendingPathComponent(candidateName)
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }

    public func availableRestoredURL(for url: URL) -> URL {
        guard fileManager.fileExists(atPath: url.path) else {
            return url
        }

        let directory = url.deletingLastPathComponent()
        let baseName = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension

        var counter = 1
        while true {
            let candidateName = ext.isEmpty ? "\(baseName)-restored-\(counter)" : "\(baseName)-restored-\(counter).\(ext)"
            let candidate = directory.appendingPathComponent(candidateName)
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }
}
