import Foundation

public struct FileItem: Identifiable, Codable, Hashable {
    public let id: UUID
    public let url: URL
    public let name: String
    public let fileExtension: String
    public let size: Int64
    public let creationDate: Date?
    public let modificationDate: Date?
    public let category: FileCategory
    public let isLargeFile: Bool

    public init(
        id: UUID = UUID(),
        url: URL,
        name: String,
        fileExtension: String,
        size: Int64,
        creationDate: Date?,
        modificationDate: Date?,
        category: FileCategory,
        isLargeFile: Bool = false
    ) {
        self.id = id
        self.url = url
        self.name = name
        self.fileExtension = fileExtension
        self.size = size
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.category = category
        self.isLargeFile = isLargeFile
    }

    public var isToday: Bool {
        let date = creationDate ?? modificationDate
        return date.map { Calendar.current.isDateInToday($0) } ?? false
    }
}
