import Foundation

enum TidyFormatters {
    static let byteCount: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        return formatter
    }()

    static let date: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    static func fileSize(_ size: Int64) -> String {
        byteCount.string(fromByteCount: size)
    }

    static func dateString(_ date: Date?) -> String {
        guard let date else {
            return "Unknown"
        }
        return Self.date.string(from: date)
    }
}
