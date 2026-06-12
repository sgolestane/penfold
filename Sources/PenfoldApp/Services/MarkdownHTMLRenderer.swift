import Foundation

enum MarkdownHTMLRenderer {
    @MainActor
    static func renderDocument(markdown: String, preferences: PreferencesStore) -> String {
        let blocks = MarkdownParser.parse(markdown)
        let body = blocks.map(renderBlock).joined(separator: "\n")

        return """
        <!doctype html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
        :root {
          color-scheme: light dark;
          --bg: Canvas;
          --fg: CanvasText;
          --muted: color-mix(in srgb, CanvasText 58%, Canvas);
          --border: color-mix(in srgb, CanvasText 18%, Canvas);
          --code-bg: color-mix(in srgb, CanvasText 7%, Canvas);
          --accent: #0a84ff;
        }
        html, body { margin: 0; padding: 0; background: var(--bg); color: var(--fg); }
        body {
          box-sizing: border-box;
          max-width: 860px;
          margin: 0 auto;
          padding: 32px 38px 56px;
          font-family: "\(preferences.previewFontFamilyCSS)", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
          font-size: \(preferences.previewFontSize)px;
          line-height: \(preferences.lineHeight);
        }
        h1, h2, h3, h4, h5, h6 { line-height: 1.18; margin: 1.45em 0 0.55em; letter-spacing: 0; }
        h1 { font-size: 2em; border-bottom: 1px solid var(--border); padding-bottom: 0.28em; }
        h2 { font-size: 1.55em; border-bottom: 1px solid var(--border); padding-bottom: 0.2em; }
        h3 { font-size: 1.28em; }
        p { margin: 0.85em 0; }
        a { color: var(--accent); text-decoration-thickness: 0.08em; }
        code {
          font-family: "SF Mono", ui-monospace, Menlo, Consolas, monospace;
          font-size: 0.92em;
          background: var(--code-bg);
          padding: 0.12em 0.35em;
          border-radius: 5px;
        }
        pre {
          overflow: auto;
          background: var(--code-bg);
          border: 1px solid var(--border);
          border-radius: 8px;
          padding: 14px 16px;
        }
        pre code { background: transparent; padding: 0; border-radius: 0; }
        blockquote {
          color: var(--muted);
          border-left: 4px solid var(--border);
          margin: 1.1em 0;
          padding: 0.05em 0 0.05em 1em;
        }
        ul, ol { padding-left: 1.45em; }
        li { margin: 0.28em 0; }
        input[type="checkbox"] { margin-right: 0.55em; }
        table {
          width: 100%;
          border-collapse: collapse;
          margin: 1.1em 0;
          font-size: 0.95em;
        }
        th, td { border: 1px solid var(--border); padding: 0.55em 0.7em; text-align: left; vertical-align: top; }
        th { background: var(--code-bg); font-weight: 650; }
        hr { border: 0; border-top: 1px solid var(--border); margin: 1.8em 0; }
        img { max-width: 100%; height: auto; }
        </style>
        </head>
        <body>
        \(body)
        </body>
        </html>
        """
    }

    private static func renderBlock(_ block: MarkdownBlock) -> String {
        switch block {
        case let .heading(level, text):
            return "<h\(level)>\(inlineHTML(text))</h\(level)>"
        case let .paragraph(text):
            return "<p>\(inlineHTML(text))</p>"
        case let .unorderedList(items):
            return "<ul>\(items.map { "<li>\(inlineHTML($0))</li>" }.joined())</ul>"
        case let .orderedList(items):
            return "<ol>\(items.map { "<li>\(inlineHTML($0))</li>" }.joined())</ol>"
        case let .taskList(items):
            return "<ul class=\"task-list\">\(items.map(renderTaskItem).joined())</ul>"
        case let .code(language, text):
            let languageClass = language.map { " class=\"language-\(escapeAttribute($0))\"" } ?? ""
            return "<pre><code\(languageClass)>\(escapeHTML(text))</code></pre>"
        case let .blockquote(text):
            return "<blockquote>\(text.components(separatedBy: "\n").map { "<p>\(inlineHTML($0))</p>" }.joined())</blockquote>"
        case .horizontalRule:
            return "<hr>"
        case let .table(headers, rows):
            return renderTable(headers: headers, rows: rows)
        }
    }

    private static func renderTaskItem(_ item: TaskItem) -> String {
        let checked = item.checked ? " checked" : ""
        return "<li><input type=\"checkbox\" disabled\(checked)>\(inlineHTML(item.text))</li>"
    }

    private static func renderTable(headers: [String], rows: [[String]]) -> String {
        let headerHTML = headers.map { "<th>\(inlineHTML($0))</th>" }.joined()
        let rowsHTML = rows.map { row in
            let cells = row.map { "<td>\(inlineHTML($0))</td>" }.joined()
            return "<tr>\(cells)</tr>"
        }.joined()
        return "<table><thead><tr>\(headerHTML)</tr></thead><tbody>\(rowsHTML)</tbody></table>"
    }

    static func inlineHTML(_ markdown: String) -> String {
        var output = escapeHTML(markdown)
        output = replace(pattern: "`([^`]+)`", in: output) { match in
            "<code>\(match[1])</code>"
        }
        output = replace(pattern: "\\*\\*([^*]+)\\*\\*", in: output) { match in
            "<strong>\(match[1])</strong>"
        }
        output = replace(pattern: "__([^_]+)__", in: output) { match in
            "<strong>\(match[1])</strong>"
        }
        output = replace(pattern: "(?<!\\*)\\*([^*]+)\\*(?!\\*)", in: output) { match in
            "<em>\(match[1])</em>"
        }
        output = replace(pattern: "_([^_]+)_", in: output) { match in
            "<em>\(match[1])</em>"
        }
        output = replace(pattern: "\\[([^\\]]+)\\]\\(([^\\)]+)\\)", in: output) { match in
            "<a href=\"\(escapeAttribute(match[2]))\">\(match[1])</a>"
        }
        return output.replacingOccurrences(of: "\n", with: "<br>")
    }

    static func escapeHTML(_ string: String) -> String {
        string
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    private static func escapeAttribute(_ string: String) -> String {
        escapeHTML(string).replacingOccurrences(of: "'", with: "&#39;")
    }

    private static func replace(pattern: String, in input: String, transform: ([String]) -> String) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return input
        }

        let nsInput = input as NSString
        let matches = regex.matches(in: input, range: NSRange(location: 0, length: nsInput.length)).reversed()
        var output = input

        for match in matches {
            let groups = (0..<match.numberOfRanges).map { index -> String in
                let range = match.range(at: index)
                guard range.location != NSNotFound else {
                    return ""
                }
                return nsInput.substring(with: range)
            }
            output = (output as NSString).replacingCharacters(in: match.range, with: transform(groups))
        }

        return output
    }
}
