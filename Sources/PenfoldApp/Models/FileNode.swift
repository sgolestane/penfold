import Foundation

struct FileNode: Identifiable, Hashable, Sendable {
    let id: String
    let url: URL
    let name: String
    let isDirectory: Bool
    let rootID: UUID
    var children: [FileNode]?

    var isMarkdownFile: Bool {
        FileScanner.isMarkdownFile(url)
    }
}

struct WorkspaceRoot: Codable, Hashable, Identifiable, Sendable {
    var id: UUID
    var displayName: String
    var path: String
    var bookmarkData: Data?

    init(id: UUID = UUID(), displayName: String, path: String, bookmarkData: Data?) {
        self.id = id
        self.displayName = displayName
        self.path = path
        self.bookmarkData = bookmarkData
    }
}
