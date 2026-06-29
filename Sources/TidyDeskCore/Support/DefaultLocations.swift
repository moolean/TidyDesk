import Foundation

public enum DefaultLocations {
    public static var downloads: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads", isDirectory: true)
    }

    public static var desktop: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop", isDirectory: true)
    }

    public static var pictures: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Pictures", isDirectory: true)
    }

    public static var documents: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Documents", isDirectory: true)
    }

    public static var defaultScanDirectories: [URL] {
        [downloads, desktop]
    }

    public static var defaultRules: [TidyRule] {
        [
            TidyRule(
                category: .screenshot,
                enabled: true,
                destinationURL: pictures.appendingPathComponent("TidyDesk/Screenshots", isDirectory: true)
            ),
            TidyRule(
                category: .image,
                enabled: true,
                destinationURL: pictures.appendingPathComponent("TidyDesk/Images", isDirectory: true),
                extensions: ["png", "jpg", "jpeg", "gif", "heic", "webp", "tiff"]
            ),
            TidyRule(
                category: .document,
                enabled: true,
                destinationURL: documents.appendingPathComponent("TidyDesk/Documents", isDirectory: true),
                extensions: ["pdf", "doc", "docx", "txt", "rtf", "md", "pages", "numbers", "key"]
            ),
            TidyRule(
                category: .trainingData,
                enabled: true,
                destinationURL: documents.appendingPathComponent("TidyDesk/Training Data", isDirectory: true),
                extensions: ["jsonl"]
            ),
            TidyRule(
                category: .presentation,
                enabled: true,
                destinationURL: documents.appendingPathComponent("TidyDesk/Presentations", isDirectory: true),
                extensions: ["pptx"]
            ),
            TidyRule(
                category: .compressedArchive,
                enabled: true,
                destinationURL: documents.appendingPathComponent("TidyDesk/Compressed Archives", isDirectory: true),
                extensions: ["zip", "rar", "7z", "tar", "gz", "bz2", "xz"]
            ),
            TidyRule(
                category: .archive,
                enabled: true,
                destinationURL: documents.appendingPathComponent("TidyDesk/Archives", isDirectory: true),
                extensions: ["json", "csv", "tsv"]
            ),
            TidyRule(
                category: .installer,
                enabled: false,
                destinationURL: downloads
            ),
            TidyRule(
                category: .largeFile,
                enabled: false,
                destinationURL: downloads
            )
        ]
    }
}
