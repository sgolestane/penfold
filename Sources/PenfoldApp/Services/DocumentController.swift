import AppKit
import Foundation
import UniformTypeIdentifiers

struct AppAlert: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let message: String
}

@MainActor
final class DocumentController: ObservableObject {
    @Published var currentFile: URL?
    @Published private(set) var savedText = ""
    @Published var text = ""
    @Published var isDirty = false
    @Published var alert: AppAlert?

    private var lastKnownModificationDate: Date?

    var displayName: String {
        currentFile?.lastPathComponent ?? "Untitled"
    }

    func updateText(_ newText: String) {
        text = newText
        isDirty = newText != savedText
    }

    func open(url: URL) {
        guard canLeaveCurrentDocument() else {
            return
        }

        do {
            let didAccess = url.startAccessingSecurityScopedResource()
            defer {
                if didAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            let loadedText = try String(contentsOf: url, encoding: .utf8)
            currentFile = url
            savedText = loadedText
            text = loadedText
            isDirty = false
            lastKnownModificationDate = modificationDate(for: url)
        } catch {
            present(error, title: "Could Not Open File")
        }
    }

    func openFile() {
        guard canLeaveCurrentDocument() else {
            return
        }

        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.penfoldMarkdown, .plainText]

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        open(url: url)
    }

    func newFile(defaultDirectory: URL?) {
        guard canLeaveCurrentDocument() else {
            return
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.penfoldMarkdown]
        panel.directoryURL = defaultDirectory
        panel.nameFieldStringValue = "Untitled.md"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        do {
            try "# Untitled\n\n".write(to: url, atomically: true, encoding: .utf8)
            open(url: url)
        } catch {
            present(error, title: "Could Not Create File")
        }
    }

    func save() {
        guard let currentFile else {
            saveAs()
            return
        }

        guard confirmExternalChangeIfNeeded(for: currentFile) else {
            return
        }

        do {
            try writeCurrentText(to: currentFile)
        } catch {
            present(error, title: "Could Not Save File")
        }
    }

    func saveAs() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.penfoldMarkdown]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = displayName.hasSuffix(".md") ? displayName : "\(displayName).md"

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        do {
            try writeCurrentText(to: url)
            currentFile = url
        } catch {
            present(error, title: "Could Not Save File")
        }
    }

    func exportHTML(preferences: PreferencesStore) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.html]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = displayName.replacingOccurrences(of: ".md", with: ".html")

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        do {
            let html = MarkdownHTMLRenderer.renderDocument(markdown: text, preferences: preferences)
            try html.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            present(error, title: "Could Not Export HTML")
        }
    }

    private func writeCurrentText(to url: URL) throws {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        try text.write(to: url, atomically: true, encoding: .utf8)
        savedText = text
        isDirty = false
        lastKnownModificationDate = modificationDate(for: url)
    }

    private func canLeaveCurrentDocument() -> Bool {
        guard isDirty else {
            return true
        }

        let alert = NSAlert()
        alert.messageText = "Save changes to \(displayName)?"
        alert.informativeText = "Your changes will be lost if you discard them."
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Discard")
        alert.addButton(withTitle: "Cancel")

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            save()
            return !isDirty
        case .alertSecondButtonReturn:
            return true
        default:
            return false
        }
    }

    private func confirmExternalChangeIfNeeded(for url: URL) -> Bool {
        guard let lastKnownModificationDate,
              let currentModificationDate = modificationDate(for: url),
              currentModificationDate > lastKnownModificationDate.addingTimeInterval(0.5) else {
            return true
        }

        let alert = NSAlert()
        alert.messageText = "File Changed on Disk"
        alert.informativeText = "Another app modified this file after Penfold opened it. Save anyway?"
        alert.addButton(withTitle: "Save Anyway")
        alert.addButton(withTitle: "Cancel")
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func modificationDate(for url: URL) -> Date? {
        try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }

    private func present(_ error: Error, title: String) {
        alert = AppAlert(title: title, message: error.localizedDescription)
    }
}

private extension UTType {
    static var penfoldMarkdown: UTType {
        UTType(filenameExtension: "md") ?? .plainText
    }
}
