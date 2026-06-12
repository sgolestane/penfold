import AppKit
import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system:
            "System"
        case .light:
            "Light"
        case .dark:
            "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            nil
        case .light:
            .light
        case .dark:
            .dark
        }
    }
}

@MainActor
final class PreferencesStore: ObservableObject {
    private enum Keys {
        static let editorFontName = "editorFontName"
        static let previewFontName = "previewFontName"
        static let editorFontSize = "editorFontSize"
        static let previewFontSize = "previewFontSize"
        static let lineHeight = "lineHeight"
        static let theme = "theme"
        static let launchMode = "launchMode"
    }

    @Published var editorFontName: String {
        didSet { save() }
    }

    @Published var previewFontName: String {
        didSet { save() }
    }

    @Published var editorFontSize: Double {
        didSet { save() }
    }

    @Published var previewFontSize: Double {
        didSet { save() }
    }

    @Published var lineHeight: Double {
        didSet { save() }
    }

    @Published var theme: AppTheme {
        didSet { save() }
    }

    @Published var launchMode: EditorMode {
        didSet { save() }
    }

    init(defaults: UserDefaults = .standard) {
        editorFontName = defaults.string(forKey: Keys.editorFontName) ?? "SF Mono"
        previewFontName = defaults.string(forKey: Keys.previewFontName) ?? "New York"

        let storedEditorSize = defaults.double(forKey: Keys.editorFontSize)
        editorFontSize = storedEditorSize > 0 ? storedEditorSize : 15

        let storedPreviewSize = defaults.double(forKey: Keys.previewFontSize)
        previewFontSize = storedPreviewSize > 0 ? storedPreviewSize : 16

        let storedLineHeight = defaults.double(forKey: Keys.lineHeight)
        lineHeight = storedLineHeight > 0 ? storedLineHeight : 1.55

        theme = AppTheme(rawValue: defaults.string(forKey: Keys.theme) ?? "") ?? .system
        launchMode = EditorMode(rawValue: defaults.string(forKey: Keys.launchMode) ?? "") ?? .split
    }

    var availableFontFamilies: [String] {
        NSFontManager.shared.availableFontFamilies.sorted()
    }

    var editorFont: NSFont {
        NSFont(name: editorFontName, size: editorFontSize)
            ?? NSFont.monospacedSystemFont(ofSize: editorFontSize, weight: .regular)
    }

    var previewFontFamilyCSS: String {
        previewFontName.replacingOccurrences(of: "\"", with: "\\\"")
    }

    func increaseFont() {
        editorFontSize = min(editorFontSize + 1, 32)
        previewFontSize = min(previewFontSize + 1, 34)
    }

    func decreaseFont() {
        editorFontSize = max(editorFontSize - 1, 10)
        previewFontSize = max(previewFontSize - 1, 11)
    }

    private func save(defaults: UserDefaults = .standard) {
        defaults.set(editorFontName, forKey: Keys.editorFontName)
        defaults.set(previewFontName, forKey: Keys.previewFontName)
        defaults.set(editorFontSize, forKey: Keys.editorFontSize)
        defaults.set(previewFontSize, forKey: Keys.previewFontSize)
        defaults.set(lineHeight, forKey: Keys.lineHeight)
        defaults.set(theme.rawValue, forKey: Keys.theme)
        defaults.set(launchMode.rawValue, forKey: Keys.launchMode)
    }
}
