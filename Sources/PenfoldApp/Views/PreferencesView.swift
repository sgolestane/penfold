import SwiftUI

struct PreferencesView: View {
    @EnvironmentObject private var preferences: PreferencesStore

    var body: some View {
        Form {
            Section("Editor") {
                Picker("Editor font", selection: $preferences.editorFontName) {
                    ForEach(preferences.availableFontFamilies, id: \.self) { font in
                        Text(font).tag(font)
                    }
                }

                HStack {
                    Text("Editor size")
                    Slider(value: $preferences.editorFontSize, in: 10...32, step: 1)
                    Text("\(Int(preferences.editorFontSize))")
                        .foregroundStyle(.secondary)
                        .frame(width: 34, alignment: .trailing)
                }
            }

            Section("Preview") {
                Picker("Preview font", selection: $preferences.previewFontName) {
                    ForEach(preferences.availableFontFamilies, id: \.self) { font in
                        Text(font).tag(font)
                    }
                }

                HStack {
                    Text("Preview size")
                    Slider(value: $preferences.previewFontSize, in: 11...34, step: 1)
                    Text("\(Int(preferences.previewFontSize))")
                        .foregroundStyle(.secondary)
                        .frame(width: 34, alignment: .trailing)
                }

                HStack {
                    Text("Line height")
                    Slider(value: $preferences.lineHeight, in: 1.1...2.2, step: 0.05)
                    Text(preferences.lineHeight, format: .number.precision(.fractionLength(2)))
                        .foregroundStyle(.secondary)
                        .frame(width: 44, alignment: .trailing)
                }
            }

            Section("Appearance") {
                Picker("Theme", selection: $preferences.theme) {
                    ForEach(AppTheme.allCases) { theme in
                        Text(theme.title).tag(theme)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Launch mode", selection: $preferences.launchMode) {
                    ForEach(EditorMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
        .padding(20)
        .frame(width: 520)
    }
}
