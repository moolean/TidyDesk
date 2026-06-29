import Foundation

public enum FileCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case screenshot
    case image
    case document
    case trainingData
    case presentation
    case compressedArchive
    case archive
    case installer
    case largeFile
    case other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .screenshot:
            "Screenshots"
        case .image:
            "Images"
        case .document:
            "Documents"
        case .trainingData:
            "Training Data"
        case .presentation:
            "Presentations"
        case .compressedArchive:
            "Compressed Archives"
        case .archive:
            "Archives"
        case .installer:
            "Installers"
        case .largeFile:
            "Large Files"
        case .other:
            "Other"
        }
    }

    public var isMoveableByDefault: Bool {
        switch self {
        case .screenshot, .image, .document, .trainingData, .presentation, .compressedArchive, .archive:
            true
        case .installer, .largeFile, .other:
            false
        }
    }
}
