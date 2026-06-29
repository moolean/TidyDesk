import Foundation

public struct TidyPlan: Codable, Hashable {
    public var items: [TidyPlanItem]

    public init(items: [TidyPlanItem]) {
        self.items = items
    }

    public var moveableItems: [TidyPlanItem] {
        items.filter(\.isMoveable)
    }
}

public struct TidyPlanItem: Identifiable, Codable, Hashable {
    public let id: UUID
    public let file: FileItem
    public let destinationURL: URL?
    public let note: String
    public let isMoveable: Bool

    public init(
        id: UUID = UUID(),
        file: FileItem,
        destinationURL: URL?,
        note: String,
        isMoveable: Bool
    ) {
        self.id = id
        self.file = file
        self.destinationURL = destinationURL
        self.note = note
        self.isMoveable = isMoveable
    }
}
