import XCTest
@testable import PenfoldApp

final class MarkdownParserTests: XCTestCase {
    func testParsesCommonBlocks() {
        let markdown = """
        # Title

        Intro **bold** text.

        - one
        - two

        ```swift
        let value = 42
        ```
        """

        let blocks = MarkdownParser.parse(markdown)

        XCTAssertEqual(blocks[0], .heading(level: 1, text: "Title"))
        XCTAssertEqual(blocks[1], .paragraph("Intro **bold** text."))
        XCTAssertEqual(blocks[2], .unorderedList(["one", "two"]))
        XCTAssertEqual(blocks[3], .code(language: "swift", text: "let value = 42"))
    }

    func testParsesTaskLists() {
        let blocks = MarkdownParser.parse("""
        - [ ] write
        - [x] ship
        """)

        XCTAssertEqual(blocks, [
            .taskList([
                TaskItem(checked: false, text: "write"),
                TaskItem(checked: true, text: "ship")
            ])
        ])
    }

    func testParsesTables() {
        let blocks = MarkdownParser.parse("""
        | Name | Status |
        | --- | --- |
        | Penfold | Building |
        """)

        XCTAssertEqual(blocks, [
            .table(headers: ["Name", "Status"], rows: [["Penfold", "Building"]])
        ])
    }

    func testEscapesHTML() {
        XCTAssertEqual(
            MarkdownHTMLRenderer.inlineHTML("A <tag> & `code`"),
            "A &lt;tag&gt; &amp; <code>code</code>"
        )
    }
}
