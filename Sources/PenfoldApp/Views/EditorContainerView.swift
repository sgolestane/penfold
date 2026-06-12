import SwiftUI

struct EditorContainerView: View {
    @EnvironmentObject private var documentController: DocumentController
    @EnvironmentObject private var preferences: PreferencesStore
    @Binding var mode: EditorMode

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()

            if documentController.currentFile == nil {
                emptyEditor
            } else {
                editorBody
            }

            Divider()
            statusBar
        }
        .navigationTitle(documentController.displayName)
    }

    private var toolbar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: documentController.isDirty ? "circle.fill" : "doc.text")
                    .font(.caption)
                    .foregroundStyle(documentController.isDirty ? .orange : .secondary)

                Text(documentController.displayName)
                    .lineLimit(1)
                    .font(.headline)
            }

            Spacer()

            Picker("Editor Mode", selection: $mode) {
                ForEach(EditorMode.allCases) { mode in
                    Label(mode.title, systemImage: mode.systemImage)
                        .tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 360)

            Divider()
                .frame(height: 22)

            Button {
                preferences.decreaseFont()
            } label: {
                Image(systemName: "textformat.size.smaller")
            }
            .help("Decrease Font Size")

            Button {
                preferences.increaseFont()
            } label: {
                Image(systemName: "textformat.size.larger")
            }
            .help("Increase Font Size")

            Button {
                documentController.save()
            } label: {
                Image(systemName: "square.and.arrow.down")
            }
            .help("Save")
            .disabled(!documentController.isDirty && documentController.currentFile != nil)
        }
        .buttonStyle(.borderless)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
    }

    @ViewBuilder
    private var editorBody: some View {
        switch mode {
        case .raw:
            MarkdownSourceEditor(text: editorText, visual: false, preferences: preferences)
        case .visual:
            MarkdownSourceEditor(text: editorText, visual: true, preferences: preferences)
        case .preview:
            MarkdownPreviewView(html: MarkdownHTMLRenderer.renderDocument(markdown: documentController.text, preferences: preferences))
        case .split:
            HSplitView {
                MarkdownSourceEditor(text: editorText, visual: false, preferences: preferences)
                    .frame(minWidth: 320)
                MarkdownPreviewView(html: MarkdownHTMLRenderer.renderDocument(markdown: documentController.text, preferences: preferences))
                    .frame(minWidth: 320)
            }
        }
    }

    private var emptyEditor: some View {
        VStack(spacing: 14) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48, weight: .regular))
                .foregroundStyle(.secondary)
            Text("Open a Markdown file")
                .font(.title2.weight(.semibold))
            Text("Add a folder from the sidebar, then choose a Markdown file to start editing.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var statusBar: some View {
        HStack(spacing: 14) {
            Text(mode.title)
            Text("\(wordCount) words")
            Text("\(documentController.text.count) characters")
            Spacer()
            if let path = documentController.currentFile?.path {
                Text(path)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
    }

    private var editorText: Binding<String> {
        Binding(
            get: { documentController.text },
            set: { documentController.updateText($0) }
        )
    }

    private var wordCount: Int {
        documentController.text
            .split { $0.isWhitespace || $0.isNewline }
            .count
    }
}
