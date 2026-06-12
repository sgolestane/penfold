import AppKit
import Foundation

@MainActor
final class WorkspaceStore: ObservableObject {
    private enum Keys {
        static let roots = "workspaceRoots"
    }

    @Published private(set) var roots: [WorkspaceRoot] = []
    @Published private(set) var trees: [FileNode] = []
    @Published var isScanning = false
    @Published var filter = ""

    init() {
        load()
        rescan()
    }

    var filteredTrees: [FileNode] {
        trees.compactMap { FileScanner.filter($0, query: filter) }
    }

    var primaryRootURL: URL? {
        roots.first.flatMap(FileScanner.resolve(root:))
    }

    func addDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        panel.prompt = "Add"
        panel.message = "Choose folders that contain Markdown files."

        guard panel.runModal() == .OK else {
            return
        }

        for url in panel.urls {
            addRoot(url)
        }
    }

    func addRoot(_ url: URL) {
        let standardizedPath = url.standardizedFileURL.path
        guard !roots.contains(where: { $0.path == standardizedPath }) else {
            return
        }

        let bookmark = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
        roots.append(
            WorkspaceRoot(
                displayName: url.lastPathComponent,
                path: standardizedPath,
                bookmarkData: bookmark
            )
        )
        save()
        rescan()
    }

    func removeRoot(id: UUID) {
        roots.removeAll { $0.id == id }
        save()
        rescan()
    }

    func rescan() {
        let snapshot = roots
        isScanning = true

        Task.detached(priority: .userInitiated) {
            let scannedTrees = snapshot.compactMap(FileScanner.scan(root:))

            await MainActor.run {
                self.trees = scannedTrees
                self.isScanning = false
            }
        }
    }

    private func load(defaults: UserDefaults = .standard) {
        guard let data = defaults.data(forKey: Keys.roots),
              let decoded = try? JSONDecoder().decode([WorkspaceRoot].self, from: data) else {
            return
        }
        roots = decoded
    }

    private func save(defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(roots) else {
            return
        }
        defaults.set(data, forKey: Keys.roots)
    }
}
