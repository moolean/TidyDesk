import SwiftUI
import TidyDeskCore

extension FileCategory {
    var symbolName: String {
        switch self {
        case .screenshot:
            "camera.viewfinder"
        case .image:
            "photo"
        case .document:
            "doc.text"
        case .trainingData:
            "tablecells"
        case .presentation:
            "rectangle.on.rectangle"
        case .compressedArchive:
            "doc.zipper"
        case .archive:
            "archivebox"
        case .installer:
            "externaldrive"
        case .largeFile:
            "internaldrive"
        case .other:
            "questionmark.folder"
        }
    }

    var accentColor: Color {
        switch self {
        case .screenshot:
            .cyan
        case .image:
            .green
        case .document:
            .blue
        case .trainingData:
            .mint
        case .presentation:
            .orange
        case .compressedArchive:
            .yellow
        case .archive:
            .teal
        case .installer:
            .indigo
        case .largeFile:
            .red
        case .other:
            .secondary
        }
    }
}
