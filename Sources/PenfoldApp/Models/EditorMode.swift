import Foundation

enum EditorMode: String, CaseIterable, Identifiable, Sendable {
    case raw
    case visual
    case preview
    case split

    var id: String { rawValue }

    var title: String {
        switch self {
        case .raw:
            "Raw"
        case .visual:
            "Visual"
        case .preview:
            "Preview"
        case .split:
            "Split"
        }
    }

    var systemImage: String {
        switch self {
        case .raw:
            "curlybraces"
        case .visual:
            "textformat"
        case .preview:
            "doc.richtext"
        case .split:
            "rectangle.split.2x1"
        }
    }
}
