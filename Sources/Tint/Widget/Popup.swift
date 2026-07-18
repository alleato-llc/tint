/// Fills its area with blank cells of the given style. Use it to clear a region
/// (e.g. behind a modal) so underlying content doesn't bleed through, since
/// widgets draw over — not opaquely — by default.
public struct Clear: Widget, Sendable {
    public var style: Style

    public init(style: Style = .default) {
        self.style = style
    }

    public func render(area: Rect, buffer: inout Buffer) {
        buffer.fill(area, cell: Cell(character: " ", style: style))
    }
}

/// A centered modal. Given the full screen (or any) area, it computes a centered
/// sub-rect of the requested size, clears it (so the backdrop doesn't show
/// through), and renders `child` there. Pair with `Overlay` to float it over the
/// base view:
///
/// ```swift
/// Overlay(background: base, foreground: Popup(width: 60, height: 20) { dialog })
/// ```
public struct Popup: Widget {
    public enum Sizing: Sendable {
        case fixed(width: Int, height: Int)
        case percent(width: Int, height: Int)
    }

    public var sizing: Sizing
    public var clearStyle: Style
    private let child: any Widget

    public init(width: Int, height: Int, clearStyle: Style = .default,
                @WidgetBuilder child: () -> any Widget) {
        self.sizing = .fixed(width: width, height: height)
        self.clearStyle = clearStyle
        self.child = child()
    }

    public init(widthPercent: Int, heightPercent: Int, clearStyle: Style = .default,
                @WidgetBuilder child: () -> any Widget) {
        self.sizing = .percent(width: widthPercent, height: heightPercent)
        self.clearStyle = clearStyle
        self.child = child()
    }

    public func render(area: Rect, buffer: inout Buffer) {
        let rect: Rect
        switch sizing {
        case let .fixed(w, h): rect = area.centered(width: w, height: h)
        case let .percent(w, h): rect = area.centered(widthPercent: w, heightPercent: h)
        }
        guard !rect.isEmpty else { return }
        Clear(style: clearStyle).render(area: rect, buffer: &buffer)
        child.render(area: rect, buffer: &buffer)
    }
}
