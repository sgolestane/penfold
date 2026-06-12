import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var workspaceStore: WorkspaceStore
    @EnvironmentObject private var documentController: DocumentController
    @EnvironmentObject private var preferences: PreferencesStore
    @EnvironmentObject private var commandRouter: CommandRouter

    @State private var sidebarVisibility: NavigationSplitViewVisibility = .all
    @State private var editorMode: EditorMode = .split
    @State private var showingCommandPalette = false

    var body: some View {
        NavigationSplitView(columnVisibility: $sidebarVisibility) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 220, ideal: 280, max: 420)
        } detail: {
            EditorContainerView(mode: $editorMode)
        }
        .preferredColorScheme(preferences.theme.colorScheme)
        .overlay(alignment: .top) {
            if showingCommandPalette {
                CommandPaletteView(
                    isPresented: $showingCommandPalette,
                    commands: paletteCommands
                )
                .padding(.top, 52)
            }
        }
        .alert(item: $documentController.alert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message), dismissButton: .default(Text("OK")))
        }
        .onAppear {
            editorMode = preferences.launchMode
        }
        .onChange(of: editorMode) { _, newValue in
            preferences.launchMode = newValue
        }
        .onReceive(commandRouter.$command.compactMap { $0 }) { command in
            handle(command)
            commandRouter.clear()
        }
    }

    private var paletteCommands: [PaletteCommand] {
        [
            PaletteCommand(title: "Open File", shortcut: "⌘O") { handle(.openFile) },
            PaletteCommand(title: "Open Folder", shortcut: "⇧⌘O") { handle(.openFolder) },
            PaletteCommand(title: "New Markdown File", shortcut: "⌘N") { handle(.newFile) },
            PaletteCommand(title: "Save", shortcut: "⌘S") { handle(.save) },
            PaletteCommand(title: "Save As", shortcut: "⇧⌘S") { handle(.saveAs) },
            PaletteCommand(title: "Export HTML", shortcut: "⇧⌘E") { handle(.exportHTML) },
            PaletteCommand(title: "Raw Mode", shortcut: "⌘1") { handle(.setMode(.raw)) },
            PaletteCommand(title: "Visual Mode", shortcut: "⌘2") { handle(.setMode(.visual)) },
            PaletteCommand(title: "Preview Mode", shortcut: "⌘3") { handle(.setMode(.preview)) },
            PaletteCommand(title: "Split Mode", shortcut: "⌘4") { handle(.setMode(.split)) },
            PaletteCommand(title: "Increase Font Size", shortcut: "⌘+") { handle(.increaseFont) },
            PaletteCommand(title: "Decrease Font Size", shortcut: "⌘-") { handle(.decreaseFont) },
            PaletteCommand(title: "Rescan Workspace", shortcut: "⌘R") { handle(.rescanWorkspace) }
        ]
    }

    private func handle(_ command: AppCommand) {
        switch command {
        case .openFile:
            documentController.openFile()
        case .openFolder:
            workspaceStore.addDirectory()
        case .newFile:
            documentController.newFile(defaultDirectory: workspaceStore.primaryRootURL)
            workspaceStore.rescan()
        case .save:
            documentController.save()
            workspaceStore.rescan()
        case .saveAs:
            documentController.saveAs()
            workspaceStore.rescan()
        case .exportHTML:
            documentController.exportHTML(preferences: preferences)
        case let .setMode(mode):
            editorMode = mode
        case .increaseFont:
            preferences.increaseFont()
        case .decreaseFont:
            preferences.decreaseFont()
        case .rescanWorkspace:
            workspaceStore.rescan()
        case .toggleSidebar:
            sidebarVisibility = sidebarVisibility == .all ? .detailOnly : .all
        case .commandPalette:
            showingCommandPalette = true
        }
    }
}
