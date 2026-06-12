import AppKit

enum MarkdownSyntaxHighlighter {
    @MainActor
    static func apply(to textView: NSTextView, visual: Bool, preferences: PreferencesStore) {
        guard let storage = textView.textStorage else {
            return
        }

        let selectedRanges = textView.selectedRanges
        let string = textView.string as NSString
        let fullRange = NSRange(location: 0, length: string.length)
        let baseFont = preferences.editorFont
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = max(0, (preferences.lineHeight - 1) * preferences.editorFontSize * 0.45)

        storage.beginEditing()
        storage.setAttributes([
            .font: baseFont,
            .foregroundColor: NSColor.labelColor,
            .paragraphStyle: paragraphStyle
        ], range: fullRange)

        guard visual else {
            storage.endEditing()
            textView.selectedRanges = selectedRanges
            return
        }

        applyCodeFences(in: string, storage: storage, baseFont: baseFont)
        applyLine(pattern: "^(#{1,6})\\s+(.+)$", in: string) { match in
            let level = match.range(at: 1).length
            let scale = max(1.08, 1.75 - (Double(level) * 0.12))
            let font = NSFont.systemFont(ofSize: baseFont.pointSize * scale, weight: .semibold)
            storage.addAttributes([
                .font: font,
                .foregroundColor: NSColor.labelColor
            ], range: match.range)
            storage.addAttributes([
                .foregroundColor: NSColor.secondaryLabelColor
            ], range: match.range(at: 1))
        }

        applyLine(pattern: "^>.*$", in: string) { match in
            storage.addAttributes([
                .foregroundColor: NSColor.secondaryLabelColor,
                .backgroundColor: NSColor.controlBackgroundColor
            ], range: match.range)
        }

        applyLine(pattern: "^\\s*([-*]|\\d+\\.)\\s+", in: string) { match in
            storage.addAttributes([
                .foregroundColor: NSColor.systemBlue,
                .font: NSFont.monospacedSystemFont(ofSize: baseFont.pointSize, weight: .semibold)
            ], range: match.range(at: 1))
        }

        apply(pattern: "`([^`]+)`", in: string) { match in
            storage.addAttributes([
                .font: NSFont.monospacedSystemFont(ofSize: baseFont.pointSize, weight: .regular),
                .backgroundColor: NSColor.controlBackgroundColor
            ], range: match.range)
        }

        apply(pattern: "\\*\\*([^*]+)\\*\\*|__([^_]+)__", in: string) { match in
            let innerRange = match.range(at: 1).location == NSNotFound ? match.range(at: 2) : match.range(at: 1)
            storage.addAttributes([
                .font: NSFont.systemFont(ofSize: baseFont.pointSize, weight: .semibold)
            ], range: innerRange)
            dimMarkdownMarkers(in: match.range, excluding: innerRange, storage: storage)
        }

        apply(pattern: "(?<!\\*)\\*([^*\\n]+)\\*(?!\\*)|_([^_\\n]+)_", in: string) { match in
            let innerRange = match.range(at: 1).location == NSNotFound ? match.range(at: 2) : match.range(at: 1)
            storage.addAttributes([
                .font: NSFontManager.shared.convert(baseFont, toHaveTrait: .italicFontMask)
            ], range: innerRange)
            dimMarkdownMarkers(in: match.range, excluding: innerRange, storage: storage)
        }

        apply(pattern: "\\[([^\\]]+)\\]\\(([^\\)]+)\\)", in: string) { match in
            storage.addAttributes([
                .foregroundColor: NSColor.linkColor,
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ], range: match.range(at: 1))
            storage.addAttributes([
                .foregroundColor: NSColor.secondaryLabelColor
            ], range: match.range(at: 2))
        }

        storage.endEditing()
        textView.selectedRanges = selectedRanges
    }

    private static func applyCodeFences(in string: NSString, storage: NSTextStorage, baseFont: NSFont) {
        apply(pattern: "(?ms)^```.*?^```", in: string) { match in
            storage.addAttributes([
                .font: NSFont.monospacedSystemFont(ofSize: baseFont.pointSize, weight: .regular),
                .foregroundColor: NSColor.labelColor,
                .backgroundColor: NSColor.controlBackgroundColor
            ], range: match.range)
        }
    }

    private static func dimMarkdownMarkers(in range: NSRange, excluding innerRange: NSRange, storage: NSTextStorage) {
        let leftLength = max(0, innerRange.location - range.location)
        let rightLocation = innerRange.location + innerRange.length
        let rightLength = max(0, range.location + range.length - rightLocation)

        if leftLength > 0 {
            storage.addAttributes([.foregroundColor: NSColor.tertiaryLabelColor], range: NSRange(location: range.location, length: leftLength))
        }
        if rightLength > 0 {
            storage.addAttributes([.foregroundColor: NSColor.tertiaryLabelColor], range: NSRange(location: rightLocation, length: rightLength))
        }
    }

    private static func applyLine(pattern: String, in string: NSString, handler: (NSTextCheckingResult) -> Void) {
        apply(pattern: pattern, options: [.anchorsMatchLines], in: string, handler: handler)
    }

    private static func apply(pattern: String, in string: NSString, handler: (NSTextCheckingResult) -> Void) {
        apply(pattern: pattern, options: [], in: string, handler: handler)
    }

    private static func apply(
        pattern: String,
        options: NSRegularExpression.Options,
        in string: NSString,
        handler: (NSTextCheckingResult) -> Void
    ) {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else {
            return
        }
        let range = NSRange(location: 0, length: string.length)
        regex.enumerateMatches(in: string as String, range: range) { match, _, _ in
            if let match {
                handler(match)
            }
        }
    }
}
