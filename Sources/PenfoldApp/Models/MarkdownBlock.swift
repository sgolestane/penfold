import Foundation

enum MarkdownBlock: Equatable, Sendable {
    case heading(level: Int, text: String)
    case paragraph(String)
    case unorderedList([String])
    case orderedList([String])
    case taskList([TaskItem])
    case code(language: String?, text: String)
    case blockquote(String)
    case horizontalRule
    case table(headers: [String], rows: [[String]])
}

struct TaskItem: Equatable, Sendable {
    let checked: Bool
    let text: String
}
