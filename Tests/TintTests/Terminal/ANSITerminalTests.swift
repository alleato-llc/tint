import Testing
@testable import Tint

@Suite struct ANSITerminalTests {
    private func buffer(_ rows: [String], style: Style = .default) -> Buffer {
        var buffer = Buffer(area: Rect(x: 0, y: 0, width: 6, height: rows.count))
        for (y, row) in rows.enumerated() { buffer.write(row, x: 0, y: y, style: style) }
        return buffer
    }

    private func text(_ bytes: [UInt8]) -> String {
        String(decoding: bytes, as: UTF8.self).replacing("\u{1b}", with: "^")
    }

    @Test func aRunMovesTheCursorOnce() {
        let terminal = ANSITerminal(colorDepth: .trueColor)
        #expect(text(terminal.frame(for: buffer(["abcdef"]))) == "^[2J^[1;1H^[0;39;49mabcdef^[0m")
    }

    @Test func onlyChangesAreWritten() {
        let terminal = ANSITerminal(colorDepth: .trueColor)
        _ = terminal.frame(for: buffer(["abcdef", "ghijkl"]))
        #expect(text(terminal.frame(for: buffer(["abcXef", "ghijYZ"])))
            == "^[1;4H^[0;39;49mX^[2;5HYZ^[0m")
        #expect(terminal.frame(for: buffer(["abcXef", "ghijYZ"])).isEmpty)
    }

    /// A terminal may give 漢 or ♪ two columns, so what follows says where it goes.
    @Test func theCursorIsPlacedAfterACharacterThatMayBeWide() {
        let terminal = ANSITerminal(colorDepth: .trueColor)
        #expect(text(terminal.frame(for: buffer(["a漢b♪c█"])))
            == "^[2J^[1;1H^[0;39;49ma漢^[1;3Hb♪^[1;5Hc█^[0m")
    }

    @Test func resizingStartsOver() {
        let terminal = ANSITerminal(colorDepth: .trueColor)
        _ = terminal.frame(for: buffer(["abcdef"]))
        #expect(text(terminal.frame(for: buffer(["abcdef", "ghijkl"]))).hasPrefix("^[2J^[1;1H"))
    }

    @Test func comingBackToTheScreenStartsOver() {
        let terminal = ANSITerminal(colorDepth: .trueColor)
        let first = terminal.frame(for: buffer(["abcdef"]))
        terminal.forgetScreen()
        #expect(terminal.frame(for: buffer(["abcdef"])) == first)
    }

    @Test func sequencesAgreeWithTheColorCodes() {
        let colors: [Color] = [.default, .red, .brightCyan, .ansi256(7), .ansi256(214), .rgb(0, 10, 255)]
        for fg in colors {
            for bg in colors {
                #expect(Style(fg: fg, bg: bg, bold: true, reversed: true).ansiSequence
                    == "\u{1b}[0;1;7;\(fg.fgCode);\(bg.bgCode)m")
            }
        }
    }
}
