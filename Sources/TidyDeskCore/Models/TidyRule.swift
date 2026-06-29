import Foundation

public struct TidyRule: Identifiable, Codable, Hashable {
    public var id: FileCategory { category }
    public var category: FileCategory
    public var enabled: Bool
    public var destinationURL: URL
    public var extensions: [String]

    public init(category: FileCategory, enabled: Bool, destinationURL: URL, extensions: [String] = []) {
        self.category = category
        self.enabled = enabled
        self.destinationURL = destinationURL
        self.extensions = extensions.map { $0.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".")) }
    }

    public func matches(fileExtension: String) -> Bool {
        extensions.contains(fileExtension.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".")))
    }

    private enum CodingKeys: String, CodingKey {
        case category
        case enabled
        case destinationURL
        case extensions
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        category = try container.decode(FileCategory.self, forKey: .category)
        enabled = try container.decode(Bool.self, forKey: .enabled)
        destinationURL = try container.decode(URL.self, forKey: .destinationURL)
        extensions = try container.decodeIfPresent([String].self, forKey: .extensions) ?? []
    }
}
