import Foundation

enum FileScanner {
    private static let ignoredDirectoryNames: Set<String> = [
        ".git",
        ".build",
        "DerivedData",
        "node_modules",
        ".swiftpm",
        ".idea",
        ".vscode"
    ]

    private static let markdownExtensions: Set<String> = [
        "md",
        "markdown",
        "mdown",
        "mkd",
        "mdx",
        "txt"
    ]

    static func isMarkdownFile(_ url: URL) -> Bool {
        markdownExtensions.contains(url.pathExtension.lowercased())
    }

    static func scan(root: WorkspaceRoot) -> FileNode? {
        guard let url = resolve(root: root) else {
            return nil
        }

        let didStartAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        return scanDirectory(url: url, rootID: root.id, depth: 0)
    }

    static func filter(_ node: FileNode, query: String) -> FileNode? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return node
        }

        let matchesSelf = node.name.localizedCaseInsensitiveContains(trimmed)
        let filteredChildren = node.children?.compactMap { filter($0, query: trimmed) }

        if matchesSelf || !(filteredChildren?.isEmpty ?? true) {
            return FileNode(
                id: node.id,
                url: node.url,
                name: node.name,
                isDirectory: node.isDirectory,
                rootID: node.rootID,
                children: filteredChildren
            )
        }

        return nil
    }

    static func resolve(root: WorkspaceRoot) -> URL? {
        if let bookmarkData = root.bookmarkData {
            var isStale = false
            if let url = try? URL(
                resolvingBookmarkData: bookmarkData,
                options: [.withSecurityScope],
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) {
                return url
            }
        }

        return URL(fileURLWithPath: root.path)
    }

    private static func scanDirectory(url: URL, rootID: UUID, depth: Int) -> FileNode {
        let resourceKeys: Set<URLResourceKey> = [.isDirectoryKey, .isRegularFileKey, .isHiddenKey]
        let children = (try? FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: Array(resourceKeys),
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        )) ?? []

        let visibleChildren = children.compactMap { child -> FileNode? in
            let values = try? child.resourceValues(forKeys: resourceKeys)
            let isDirectory = values?.isDirectory == true
            let isFile = values?.isRegularFile == true
            let name = child.lastPathComponent

            if isDirectory {
                guard !ignoredDirectoryNames.contains(name), depth < 16 else {
                    return nil
                }
                return scanDirectory(url: child, rootID: rootID, depth: depth + 1)
            }

            guard isFile, isMarkdownFile(child) else {
                return nil
            }

            return FileNode(
                id: child.standardizedFileURL.path,
                url: child,
                name: name,
                isDirectory: false,
                rootID: rootID,
                children: nil
            )
        }
        .sorted { left, right in
            if left.isDirectory != right.isDirectory {
                return left.isDirectory
            }
            return left.name.localizedStandardCompare(right.name) == .orderedAscending
        }

        return FileNode(
            id: url.standardizedFileURL.path,
            url: url,
            name: url.lastPathComponent,
            isDirectory: true,
            rootID: rootID,
            children: visibleChildren
        )
    }
}
