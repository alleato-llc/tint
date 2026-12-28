/// A scrollable list widget with selection highlight.
public struct ListWidget: Widget, Sendable {
    public struct Item: Sendable {
        public let line: TextLine
        public let style: Style

        public var text: String { line.spans.map(\.text).joined() }

        public init(_ text: String, style: Style = .default) {
            self.line = TextLine(text)
            self.style = style
        }

        /// A row whose parts are styled separately. When selected, the
        /// highlight is merged over each span, so a highlight that sets only a
        /// background keeps the row's own colors.
        public init(_ line: TextLine, style: Style = .default) {
            self.line = line
            self.style = style
        }
    }

    public let items: [Item]
    public var selected: Int?
    public var highlightStyle: Style
    public var highlightSymbol: String
    public var horizontalOffset: Int

    public init(
        items: [Item],
        selected: Int? = nil,
        highlightStyle: Style = Style(fg: .black, bg: .white, bold: true),
        highlightSymbol: String = "> ",
        horizontalOffset: Int = 0
    ) {
        self.items = items
        self.selected = selected
        self.highlightStyle = highlightStyle
        self.highlightSymbol = highlightSymbol
        self.horizontalOffset = horizontalOffset
    }

    public func render(area: Rect, buffer: inout Buffer) {
        guard !area.isEmpty, !items.isEmpty else { return }

        let visibleCount = area.height
        let offset = scrollOffset(selected: selected ?? 0, total: items.count, visible: visibleCount)
        let symbolWidth = highlightSymbol.count
        let textWidth = area.width - symbolWidth

        for i in 0..<visibleCount {
            let itemIndex = offset + i
            guard itemIndex < items.count else { break }
            let y = area.y + i
            let item = items[itemIndex]
            let isSelected = itemIndex == selected

            if isSelected {
                buffer.fill(
                    Rect(x: area.x, y: y, width: area.width, height: 1),
                    cell: Cell(character: " ", style: highlightStyle)
                )
                buffer.write(highlightSymbol, x: area.x, y: y, style: highlightStyle)
            } else {
                let padding = String(repeating: " ", count: symbolWidth)
                buffer.write(padding, x: area.x, y: y, style: item.style)
            }
            write(item, highlighted: isSelected, x: area.x + symbolWidth, y: y,
                  width: textWidth, buffer: &buffer)
        }
    }

    private func scrollOffset(selected: Int, total: Int, visible: Int) -> Int {
        guard visible < total else { return 0 }
        let halfVisible = visible / 2
        if selected <= halfVisible {
            return 0
        } else if selected >= total - halfVisible {
            return total - visible
        } else {
            return selected - halfVisible
        }
    }

    private func write(
        _ item: Item, highlighted: Bool, x: Int, y: Int, width: Int, buffer: inout Buffer
    ) {
        var column = -max(0, horizontalOffset)
        for span in item.line.spans {
            let base = item.style.merging(span.style)
            let style = highlighted ? base.merging(highlightStyle) : base
            for character in span.text {
                guard column < width else { return }
                if column >= 0 {
                    buffer[x + column, y] = Cell(character: character, style: style)
                }
                column += 1
            }
        }
    }
}
