import Foundation

enum MarkdownParser {
    static func parse(_ markdown: String) -> [MarkdownBlock] {
        let lines = markdown.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        var blocks: [MarkdownBlock] = []
        var index = 0

        while index < lines.count {
            let line = lines[index]
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.isEmpty {
                index += 1
                continue
            }

            if let code = parseCodeFence(lines: lines, index: &index) {
                blocks.append(code)
                continue
            }

            if let heading = parseHeading(line) {
                blocks.append(heading)
                index += 1
                continue
            }

            if isHorizontalRule(trimmed) {
                blocks.append(.horizontalRule)
                index += 1
                continue
            }

            if let table = parseTable(lines: lines, index: &index) {
                blocks.append(table)
                continue
            }

            if let taskList = parseTaskList(lines: lines, index: &index) {
                blocks.append(taskList)
                continue
            }

            if let unorderedList = parseUnorderedList(lines: lines, index: &index) {
                blocks.append(unorderedList)
                continue
            }

            if let orderedList = parseOrderedList(lines: lines, index: &index) {
                blocks.append(orderedList)
                continue
            }

            if line.trimmingCharacters(in: .whitespaces).hasPrefix(">") {
                blocks.append(parseBlockquote(lines: lines, index: &index))
                continue
            }

            blocks.append(parseParagraph(lines: lines, index: &index))
        }

        return blocks
    }

    private static func parseHeading(_ line: String) -> MarkdownBlock? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        let hashes = trimmed.prefix { $0 == "#" }.count
        guard (1...6).contains(hashes),
              trimmed.dropFirst(hashes).first == " " else {
            return nil
        }
        return .heading(level: hashes, text: String(trimmed.dropFirst(hashes + 1)))
    }

    private static func parseCodeFence(lines: [String], index: inout Int) -> MarkdownBlock? {
        let opener = lines[index].trimmingCharacters(in: .whitespaces)
        guard opener.hasPrefix("```") else {
            return nil
        }

        let language = opener.dropFirst(3).trimmingCharacters(in: .whitespacesAndNewlines)
        index += 1
        var body: [String] = []

        while index < lines.count {
            let line = lines[index]
            if line.trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                index += 1
                break
            }
            body.append(line)
            index += 1
        }

        return .code(language: language.isEmpty ? nil : language, text: body.joined(separator: "\n"))
    }

    private static func parseTable(lines: [String], index: inout Int) -> MarkdownBlock? {
        guard index + 1 < lines.count else {
            return nil
        }

        let headerLine = lines[index]
        let separatorLine = lines[index + 1]
        guard headerLine.contains("|"), isTableSeparator(separatorLine) else {
            return nil
        }

        let headers = splitTableRow(headerLine)
        guard !headers.isEmpty else {
            return nil
        }

        index += 2
        var rows: [[String]] = []
        while index < lines.count, lines[index].contains("|"), !lines[index].trimmingCharacters(in: .whitespaces).isEmpty {
            rows.append(splitTableRow(lines[index]))
            index += 1
        }

        return .table(headers: headers, rows: rows)
    }

    private static func isTableSeparator(_ line: String) -> Bool {
        let cells = splitTableRow(line)
        guard !cells.isEmpty else {
            return false
        }
        return cells.allSatisfy { cell in
            let trimmed = cell.trimmingCharacters(in: .whitespaces)
            return trimmed.count >= 3 && trimmed.allSatisfy { $0 == "-" || $0 == ":" }
        }
    }

    private static func splitTableRow(_ line: String) -> [String] {
        var trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("|") {
            trimmed.removeFirst()
        }
        if trimmed.hasSuffix("|") {
            trimmed.removeLast()
        }
        return trimmed.split(separator: "|", omittingEmptySubsequences: false).map {
            String($0).trimmingCharacters(in: .whitespaces)
        }
    }

    private static func parseTaskList(lines: [String], index: inout Int) -> MarkdownBlock? {
        var items: [TaskItem] = []
        var cursor = index

        while cursor < lines.count {
            let trimmed = lines[cursor].trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("- [") || trimmed.hasPrefix("* [") else {
                break
            }
            guard trimmed.count >= 6 else {
                break
            }

            let markerIndex = trimmed.index(trimmed.startIndex, offsetBy: 3)
            let closeIndex = trimmed.index(trimmed.startIndex, offsetBy: 4)
            guard trimmed[closeIndex] == "]" else {
                break
            }

            let checked = trimmed[markerIndex] == "x" || trimmed[markerIndex] == "X"
            let textStart = trimmed.index(trimmed.startIndex, offsetBy: 6)
            items.append(TaskItem(checked: checked, text: String(trimmed[textStart...])))
            cursor += 1
        }

        guard !items.isEmpty else {
            return nil
        }

        index = cursor
        return .taskList(items)
    }

    private static func parseUnorderedList(lines: [String], index: inout Int) -> MarkdownBlock? {
        var items: [String] = []
        var cursor = index

        while cursor < lines.count {
            let trimmed = lines[cursor].trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") else {
                break
            }
            items.append(String(trimmed.dropFirst(2)))
            cursor += 1
        }

        guard !items.isEmpty else {
            return nil
        }

        index = cursor
        return .unorderedList(items)
    }

    private static func parseOrderedList(lines: [String], index: inout Int) -> MarkdownBlock? {
        var items: [String] = []
        var cursor = index

        while cursor < lines.count {
            let trimmed = lines[cursor].trimmingCharacters(in: .whitespaces)
            guard let dot = trimmed.firstIndex(of: "."),
                  trimmed[..<dot].allSatisfy(\.isNumber),
                  trimmed.index(after: dot) < trimmed.endIndex,
                  trimmed[trimmed.index(after: dot)] == " " else {
                break
            }
            items.append(String(trimmed[trimmed.index(dot, offsetBy: 2)...]))
            cursor += 1
        }

        guard !items.isEmpty else {
            return nil
        }

        index = cursor
        return .orderedList(items)
    }

    private static func parseBlockquote(lines: [String], index: inout Int) -> MarkdownBlock {
        var quoteLines: [String] = []
        while index < lines.count {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix(">") else {
                break
            }
            quoteLines.append(String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces))
            index += 1
        }
        return .blockquote(quoteLines.joined(separator: "\n"))
    }

    private static func parseParagraph(lines: [String], index: inout Int) -> MarkdownBlock {
        var paragraphLines: [String] = []
        while index < lines.count {
            let line = lines[index]
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("```") || parseHeading(line) != nil || isHorizontalRule(trimmed) {
                break
            }
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix(">") || looksLikeOrderedList(trimmed) {
                break
            }
            if index + 1 < lines.count, line.contains("|"), isTableSeparator(lines[index + 1]) {
                break
            }
            paragraphLines.append(line)
            index += 1
        }
        return .paragraph(paragraphLines.joined(separator: "\n"))
    }

    private static func looksLikeOrderedList(_ trimmed: String) -> Bool {
        guard let dot = trimmed.firstIndex(of: ".") else {
            return false
        }
        return trimmed[..<dot].allSatisfy(\.isNumber)
    }

    private static func isHorizontalRule(_ trimmed: String) -> Bool {
        guard trimmed.count >= 3 else {
            return false
        }
        return trimmed.allSatisfy { $0 == "-" } || trimmed.allSatisfy { $0 == "*" } || trimmed.allSatisfy { $0 == "_" }
    }
}
