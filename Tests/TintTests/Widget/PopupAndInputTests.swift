import Testing
@testable import Tint

@Suite struct RectCenteredTests {
    @Test func centersFixedSize() {
        let area = Rect(x: 0, y: 0, width: 20, height: 10)
        let c = area.centered(width: 10, height: 4)
        #expect(c == Rect(x: 5, y: 3, width: 10, height: 4))
    }

    @Test func clampsToReceiver() {
        let area = Rect(x: 0, y: 0, width: 10, height: 4)
        let c = area.centered(width: 999, height: 999)
        #expect(c == area)  // never larger than the container
    }

    @Test func centersByPercent() {
        let area = Rect(x: 0, y: 0, width: 100, height: 20)
        let c = area.centered(widthPercent: 50, heightPercent: 50)
        #expect(c == Rect(x: 25, y: 5, width: 50, height: 10))
    }
}

@Suite struct ClearAndPopupTests {
    @Test func clearBlanksRegion() {
        var buf = Buffer(area: Rect(x: 0, y: 0, width: 6, height: 2))
        buf.write("XXXXXX", x: 0, y: 0)
        Clear().render(area: Rect(x: 1, y: 0, width: 3, height: 1), buffer: &buf)
        #expect(buf.textAt(row: 0) == "X   XX")
    }

    @Test func popupCentersClearsAndDrawsChild() {
        var buf = Buffer(area: Rect(x: 0, y: 0, width: 20, height: 6))
        // fill background so we can see the clear
        for y in 0..<6 { buf.write(String(repeating: ".", count: 20), x: 0, y: y) }
        let popup = Popup(width: 8, height: 3) {
            Block(title: "Hi", borderStyle: .plain)
        }
        popup.render(area: buf.area, buffer: &buf)
        // centered 8x3 at x=6,y=1 → top border row 1 begins at col 6 with a corner
        #expect(buf[6, 1].character == "┌")
        #expect(buf[13, 1].character == "┐")
        // area outside the popup is untouched background
        #expect(buf[0, 0].character == ".")
    }
}

@Suite struct TextInputTests {
    @Test func rendersTextWithCursor() {
        var buf = Buffer(area: Rect(x: 0, y: 0, width: 10, height: 1))
        TextInput("abc").render(area: buf.area, buffer: &buf)
        #expect(buf.textAt(row: 0).hasPrefix("abc"))
        // cursor block sits just after the text
        #expect(buf[3, 0].style.reversed)
    }

    @Test func rendersPlaceholderWhenEmpty() {
        var buf = Buffer(area: Rect(x: 0, y: 0, width: 12, height: 1))
        TextInput("", placeholder: "search…").render(area: buf.area, buffer: &buf)
        #expect(buf.textAt(row: 0).contains("search"))
    }

    @Test func editAppendsAndDeletes() {
        var s = ""
        #expect(TextInput.edit(&s, key: .char("h")))
        #expect(TextInput.edit(&s, key: .char("i")))
        #expect(s == "hi")
        #expect(TextInput.edit(&s, key: .backspace))
        #expect(s == "h")
        // non-editing keys are not consumed
        #expect(!TextInput.edit(&s, key: .enter))
        #expect(!TextInput.edit(&s, key: .up))
    }

    @Test func scrollsToKeepCursorVisible() {
        var buf = Buffer(area: Rect(x: 0, y: 0, width: 4, height: 1))
        TextInput("abcdefgh").render(area: buf.area, buffer: &buf)
        // only the tail fits (width 4, 1 reserved for cursor → last 3 chars)
        #expect(buf.textAt(row: 0).hasPrefix("fgh"))
    }
}
