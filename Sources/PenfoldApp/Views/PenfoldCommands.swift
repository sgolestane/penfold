import SwiftUI

struct PenfoldCommands: Commands {
    @ObservedObject var workspaceStore: WorkspaceStore
    @ObservedObject var documentController: DocumentController
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var commandRouter: CommandRouter

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Markdown File") {
                commandRouter.send(.newFile)
            }
            .keyboardShortcut("n", modifiers: [.command])

            Button("Open File...") {
                commandRouter.send(.openFile)
            }
            .keyboardShortcut("o", modifiers: [.command])

            Button("Open Folder...") {
                commandRouter.send(.openFolder)
            }
            .keyboardShortcut("o", modifiers: [.command, .shift])
        }

        CommandGroup(after: .saveItem) {
            Button("Save As...") {
                commandRouter.send(.saveAs)
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])

            Button("Export HTML...") {
                commandRouter.send(.exportHTML)
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])
        }

        CommandMenu("Editor") {
            Button("Raw Markdown") {
                commandRouter.send(.setMode(.raw))
            }
            .keyboardShortcut("1", modifiers: [.command])

            Button("Visual Markdown") {
                commandRouter.send(.setMode(.visual))
            }
            .keyboardShortcut("2", modifiers: [.command])

            Button("Rendered Preview") {
                commandRouter.send(.setMode(.preview))
            }
            .keyboardShortcut("3", modifiers: [.command])

            Button("Split Editor") {
                commandRouter.send(.setMode(.split))
            }
            .keyboardShortcut("4", modifiers: [.command])

            Divider()

            Button("Increase Font Size") {
                commandRouter.send(.increaseFont)
            }
            .keyboardShortcut("+", modifiers: [.command])

            Button("Decrease Font Size") {
                commandRouter.send(.decreaseFont)
            }
            .keyboardShortcut("-", modifiers: [.command])

            Divider()

            Button("Command Palette...") {
                commandRouter.send(.commandPalette)
            }
            .keyboardShortcut("p", modifiers: [.command, .shift])
        }

        CommandMenu("Workspace") {
            Button("Rescan Workspace") {
                commandRouter.send(.rescanWorkspace)
            }
            .keyboardShortcut("r", modifiers: [.command])

            Button("Toggle Sidebar") {
                commandRouter.send(.toggleSidebar)
            }
            .keyboardShortcut("0", modifiers: [.command])
        }
    }
}
