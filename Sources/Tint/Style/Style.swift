public struct Style: Equatable, Hashable, Sendable {
    public var fg: Color
    public var bg: Color
    public var bold: Bool
    public var italic: Bool
    public var underline: Bool
    public var dim: Bool
    public var reversed: Bool

    public init(
        fg: Color = .default,
        bg: Color = .default,
        bold: Bool = false,
        italic: Bool = false,
        underline: Bool = false,
        dim: Bool = false,
        reversed: Bool = false
    ) {
        self.fg = fg
        self.bg = bg
        self.bold = bold
        self.italic = italic
        self.underline = underline
        self.dim = dim
        self.reversed = reversed
    }

    public static let `default` = Style()

    /// Returns the ANSI SGR escape sequence for this style.
    public var ansiSequence: String { ansiSequence(depth: .trueColor) }

    /// The escape sequence for a terminal that shows this many colors.
    public func ansiSequence(depth: ColorDepth) -> String {
        var bytes: [UInt8] = []
        appendSequence(to: &bytes, depth: depth)
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Bytes rather than strings: a screen that is all movement needs one of
    /// these for nearly every cell of every frame.
    func appendSequence(to output: inout [UInt8], depth: ColorDepth) {
        output += "\u{1b}[0".utf8 // reset first
        if bold { output += ";1".utf8 }
        if dim { output += ";2".utf8 }
        if italic { output += ";3".utf8 }
        if underline { output += ";4".utf8 }
        if reversed { output += ";7".utf8 }
        fg.reduced(to: depth).appendCode(to: &output, background: false)
        bg.reduced(to: depth).appendCode(to: &output, background: true)
        output.append(UInt8(ascii: "m"))
    }

    /// Merges another style on top, overriding non-default values.
    public func merging(_ other: Style) -> Style {
        Style(
            fg: other.fg != .default ? other.fg : fg,
            bg: other.bg != .default ? other.bg : bg,
            bold: other.bold || bold,
            italic: other.italic || italic,
            underline: other.underline || underline,
            dim: other.dim || dim,
            reversed: other.reversed || reversed
        )
    }
}
