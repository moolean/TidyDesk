import Foundation

public struct FileScanner {
    public var fileManager: FileManager
    public var largeFileThreshold: Int64

    public init(fileManager: FileManager = .default, largeFileThreshold: Int64 = 500 * 1_024 * 1_024) {
        self.fileManager = fileManager
        self.largeFileThreshold = largeFileThreshold
    }

    public func scan(directories: [URL], rules: [TidyRule] = DefaultLocations.defaultRules) throws -> [FileItem] {
        try directories.flatMap { directory in
            try scan(directory: directory, rules: rules)
        }
        .sorted { lhs, rhs in
            (lhs.modificationDate ?? .distantPast) > (rhs.modificationDate ?? .distantPast)
        }
    }

    public func scan(directory: URL, rules: [TidyRule] = DefaultLocations.defaultRules) throws -> [FileItem] {
        let resourceKeys: Set<URLResourceKey> = [
            .isRegularFileKey,
            .isHiddenKey,
            .fileSizeKey,
            .creationDateKey,
            .contentModificationDateKey,
            .localizedNameKey
        ]
        let urls = try fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: Array(resourceKeys),
            options: [.skipsPackageDescendants]
        )

        return urls.compactMap { url in
            makeItem(from: url, resourceKeys: resourceKeys, rules: rules)
        }
    }

    public func scanBestEffort(directories: [URL], rules: [TidyRule] = DefaultLocations.defaultRules) -> (files: [FileItem], errors: [URL: Error]) {
        var files: [FileItem] = []
        var errors: [URL: Error] = [:]

        for directory in directories {
            do {
                files.append(contentsOf: try scan(directory: directory, rules: rules))
            } catch {
                errors[directory] = error
            }
        }

        return (
            files.sorted { ($0.modificationDate ?? .distantPast) > ($1.modificationDate ?? .distantPast) },
            errors
        )
    }

    private func makeItem(from url: URL, resourceKeys: Set<URLResourceKey>, rules: [TidyRule]) -> FileItem? {
        guard let values = try? url.resourceValues(forKeys: resourceKeys),
              values.isRegularFile == true,
              values.isHidden != true,
              shouldInclude(url: url)
        else {
            return nil
        }

        let name = values.localizedName ?? url.lastPathComponent
        let size = Int64(values.fileSize ?? 0)
        let ext = url.pathExtension.lowercased()
        let category = categorize(url: url, name: name, rules: rules)

        return FileItem(
            url: url,
            name: name,
            fileExtension: ext,
            size: size,
            creationDate: values.creationDate,
            modificationDate: values.contentModificationDate,
            category: category,
            isLargeFile: size >= largeFileThreshold
        )
    }

    private func shouldInclude(url: URL) -> Bool {
        let name = url.lastPathComponent
        let ignoredSuffixes = [".download", ".crdownload", ".part", ".tmp"]
        return !name.hasPrefix(".") && !ignoredSuffixes.contains { name.lowercased().hasSuffix($0) }
    }

    private func categorize(url: URL, name: String, rules: [TidyRule]) -> FileCategory {
        let ext = url.pathExtension.lowercased()

        if isScreenshot(name: name) {
            return .screenshot
        }

        if ["dmg", "pkg"].contains(ext) {
            return .installer
        }

        if let matchingRule = rules.first(where: { $0.category != .screenshot && $0.matches(fileExtension: ext) }) {
            return matchingRule.category
        }

        return .other
    }

    private func isScreenshot(name: String) -> Bool {
        let lowercased = name.lowercased()
        return lowercased.hasPrefix("screenshot")
            || lowercased.hasPrefix("screen shot")
            || lowercased.hasPrefix("截屏")
            || lowercased.hasPrefix("屏幕截图")
    }
}
