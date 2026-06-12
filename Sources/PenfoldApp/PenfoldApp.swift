import SwiftUI

@main
struct PenfoldApplication: App {
    @StateObject private var workspaceStore = WorkspaceStore()
    @StateObject private var documentController = DocumentController()
    @StateObject private var preferences = PreferencesStore()
    @StateObject private var commandRouter = CommandRouter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(workspaceStore)
                .environmentObject(documentController)
                .environmentObject(preferences)
                .environmentObject(commandRouter)
                .onOpenURL { url in
                    documentController.open(url: url)
                }
        }
        .commands {
            PenfoldCommands(
                workspaceStore: workspaceStore,
                documentController: documentController,
                preferences: preferences,
                commandRouter: commandRouter
            )
        }

        Settings {
            PreferencesView()
                .environmentObject(preferences)
        }
    }
}
