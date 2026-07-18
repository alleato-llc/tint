/// A single-line text input. Immediate-mode like the rest of Tint: it renders a
/// caller-owned `String` plus a block cursor; the caller mutates the string in
/// its `onKey` handler (use `TextInput.edit` for the standard editing keys).
///
/// ```swift
/// var query = ""
/// // in render:
/// TextInput(query, placeholder: "search…").render(area: row, buffer: &buffer)
/// // in onKey:
/// _ = TextInput.edit(&query, key: key)
/// ```
public struct TextInput: Widget, Sendable {
    public var text: String
    public var placeholder: String
    public var style: Style
    public var placeholderStyle: Style
    public var cursorStyle: Style
    public var showCursor: Bool

    public init(_ text: String,
                placeholder: String = "",
                style: Style = .default,
                placeholderStyle: Style = Style(fg: .brightBlack, dim: true),
                cursorStyle: Style = Style(reversed: true),
                showCursor: Bool = true) {
        self.text = text
        self.placeholder = placeholder
        self.style = style
        self.placeholderStyle = placeholderStyle
        self.cursorStyle = cursorStyle
        self.showCursor = showCursor
    }

    public func render(area: Rect, buffer: inout Buffer) {
        guard !area.isEmpty else { return }

        if text.isEmpty && !placeholder.isEmpty {
            buffer.write(String(placeholder.prefix(area.width)), x: area.x, y: area.y, style: placeholderStyle)
            if showCursor {
                buffer[area.x, area.y] = Cell(character: placeholder.first ?? " ", style: cursorStyle)
            }
            return
        }

        // Keep the cursor visible by scrolling the text left when it overflows.
        let cursorRoom = showCursor ? 1 : 0
        let maxTextWidth = max(0, area.width - cursorRoom)
        let visible = text.count > maxTextWidth
            ? String(text.suffix(maxTextWidth))
            : text
        buffer.write(visible, x: area.x, y: area.y, style: style)

        if showCursor {
            let cx = area.x + min(visible.count, max(0, area.width - 1))
            buffer[cx, area.y] = Cell(character: " ", style: cursorStyle)
        }
    }

    /// Apply a standard text-editing key to `text`. Returns `true` if the key was
    /// consumed (a printable character or backspace/delete), `false` otherwise —
    /// so the caller can fall through to other handling (Enter, Esc, arrows…).
    @discardableResult
    public static func edit(_ text: inout String, key: Key) -> Bool {
        switch key {
        case let .char(c):
            text.append(c)
            return true
        case .backspace, .delete:
            if !text.isEmpty { text.removeLast() }
            return true
        default:
            return false
        }
    }
}
