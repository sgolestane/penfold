import SwiftUI

struct PaletteCommand: Identifiable {
    let id = UUID()
    let title: String
    let shortcut: String
    let action: () -> Void
}

struct CommandPaletteView: View {
    @Binding var isPresented: Bool
    let commands: [PaletteCommand]

    @State private var query = ""
    @FocusState private var focused: Bool

    private var filteredCommands: [PaletteCommand] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return commands
        }
        return commands.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "command")
                    .foregroundStyle(.secondary)
                TextField("Run command", text: $query)
                    .textFieldStyle(.plain)
                    .focused($focused)
                    .onSubmit {
                        run(filteredCommands.first)
                    }
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
            }
            .padding(12)

            Divider()

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(filteredCommands) { command in
                        Button {
                            run(command)
                        } label: {
                            HStack {
                                Text(command.title)
                                Spacer()
                                Text(command.shortcut)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Divider()
                    }
                }
            }
            .frame(maxHeight: 320)
        }
        .frame(width: 520)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.separator, lineWidth: 1)
        }
        .shadow(radius: 24, y: 12)
        .onAppear {
            focused = true
        }
    }

    private func run(_ command: PaletteCommand?) {
        guard let command else {
            return
        }
        isPresented = false
        command.action()
    }
}
