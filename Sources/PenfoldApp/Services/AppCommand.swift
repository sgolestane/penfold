import Foundation

enum AppCommand: Equatable, Sendable {
    case openFile
    case openFolder
    case newFile
    case save
    case saveAs
    case exportHTML
    case setMode(EditorMode)
    case increaseFont
    case decreaseFont
    case rescanWorkspace
    case toggleSidebar
    case commandPalette
}

@MainActor
final class CommandRouter: ObservableObject {
    @Published var command: AppCommand?

    func send(_ command: AppCommand) {
        self.command = command
    }

    func clear() {
        command = nil
    }
}
