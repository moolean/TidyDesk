import Foundation

public enum TidyHistoryStatus: String, Codable, Hashable {
    case moved
    case skipped
    case failed
    case restored
}

public struct TidyHistoryEntry: Identifiable, Codable, Hashable {
    public let id: UUID
    public let batchID: UUID
    public let source: URL
    public let destination: URL?
    public let status: TidyHistoryStatus
    public let message: String
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        batchID: UUID = UUID(),
        source: URL,
        destination: URL?,
        status: TidyHistoryStatus,
        message: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.batchID = batchID
        self.source = source
        self.destination = destination
        self.status = status
        self.message = message
        self.timestamp = timestamp
    }

    public var canUndoMove: Bool {
        status == .moved && destination != nil
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case batchID
        case source
        case destination
        case status
        case message
        case timestamp
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        batchID = try container.decodeIfPresent(UUID.self, forKey: .batchID) ?? UUID()
        source = try container.decode(URL.self, forKey: .source)
        destination = try container.decodeIfPresent(URL.self, forKey: .destination)
        status = try container.decode(TidyHistoryStatus.self, forKey: .status)
        message = try container.decode(String.self, forKey: .message)
        timestamp = try container.decodeIfPresent(Date.self, forKey: .timestamp) ?? Date()
    }
}
