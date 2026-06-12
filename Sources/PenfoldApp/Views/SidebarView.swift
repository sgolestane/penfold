import SwiftUI

struct SidebarView: View {
    @EnvironmentObject private var workspaceStore: WorkspaceStore
    @EnvironmentObject private var documentController: DocumentController

    var body: some View {
        VStack(spacing: 0) {
            List {
                if workspaceStore.filteredTrees.isEmpty {
                    emptyState
                } else {
                    OutlineGroup(workspaceStore.filteredTrees, children: \.children) { node in
                        FileNodeRow(node: node)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if !node.isDirectory {
                                    documentController.open(url: node.url)
                                }
                            }
                            .contextMenu {
                                if node.isDirectory, workspaceStore.roots.contains(where: { $0.id == node.rootID && $0.path == node.url.path }) {
                                    Button("Remove Folder") {
                                        workspaceStore.removeRoot(id: node.rootID)
                                    }
                                }
                                Button("Reveal in Finder") {
                                    NSWorkspace.shared.activateFileViewerSelecting([node.url])
                                }
                            }
                    }
                }
            }
            .listStyle(.sidebar)
            .searchable(text: $workspaceStore.filter, placement: .sidebar, prompt: "Search files")

            Divider()

            HStack {
                Button {
                    workspaceStore.addDirectory()
                } label: {
                    Label("Add Folder", systemImage: "folder.badge.plus")
                }

                Spacer()

                Button {
                    workspaceStore.rescan()
                } label: {
                    Image(systemName: workspaceStore.isScanning ? "arrow.triangle.2.circlepath.circle" : "arrow.triangle.2.circlepath")
                }
                .help("Rescan Workspace")
            }
            .buttonStyle(.borderless)
            .padding(10)
        }
        .navigationTitle("Folders")
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "folder")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("No folders added")
                .font(.headline)
            Text("Add an existing folder to browse Markdown files.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                workspaceStore.addDirectory()
            } label: {
                Label("Add Folder", systemImage: "plus")
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 24)
    }
}

private struct FileNodeRow: View {
    @EnvironmentObject private var documentController: DocumentController
    let node: FileNode

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: iconName)
                .foregroundStyle(node.isDirectory ? .blue : .secondary)
                .frame(width: 18)

            Text(node.name)
                .lineLimit(1)

            Spacer(minLength: 4)

            if documentController.currentFile?.standardizedFileURL == node.url.standardizedFileURL {
                Image(systemName: documentController.isDirty ? "circle.fill" : "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(documentController.isDirty ? .orange : .green)
            }
        }
        .help(node.url.path)
    }

    private var iconName: String {
        if node.isDirectory {
            return "folder"
        }
        return node.url.pathExtension.lowercased() == "mdx" ? "doc.badge.gearshape" : "doc.text"
    }
}
