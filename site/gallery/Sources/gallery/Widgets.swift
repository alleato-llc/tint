import Tint

// The page shows the code between a `// snippet:` and the next `// end` beside what it
// drew, so the two cannot disagree.

let builds = [
    ("ok  ", Color.green, "tint", "main"), ("ok  ", .green, "aux", "main"),
    ("fail", .red, "loblolly", "fix/plan-width"), ("ok  ", .green, "pickle-kit", "main"),
]

struct Example {
    let name: String
    let width: Int
    let height: Int
    let draw: (Rect, inout Buffer) -> Void
}

var examples: [Example] { [
    Example(name: "list", width: 38, height: 6) { area, buffer in
        // snippet: list
        ListWidget(
            items: builds.map { status, color, name, _ in
                .init(TextLine([
                    StyledSpan(status + " ",
                               style: Style(fg: color)),
                    StyledSpan(name,
                               style: Style(bold: true)),
                ]))
            },
            selected: 2,
            highlightStyle: Style(bg: .rgb(35, 62, 74)),
            highlightSymbol: "> "
        ).render(area: area, buffer: &buffer)
        // end
    },
    Example(name: "table", width: 38, height: 6) { area, buffer in
        // snippet: table
        Table(
            columns: [
                .init("Build", width: .fill),
                .init("Branch", width: .fixed(14)),
            ],
            rows: builds.map { .init([$0.2, $0.3]) },
            selected: 0,
            headerStyle: Style(fg: .brightCyan, bold: true),
            highlightStyle: Style(bg: .rgb(35, 62, 74))
        ).render(area: area, buffer: &buffer)
        // end
    },
    Example(name: "gauge", width: 38, height: 4) { area, buffer in
        // snippet: gauge
        WidgetStack([
            Gauge(label: "Tests ", progress: 1,
                  barStyle: Style(fg: .green)),
            Gauge(label: "Docs  ", progress: 0.62,
                  barStyle: Style(fg: .yellow)),
            ProgressBar(progress: 0.35,
                        filledStyle: Style(fg: .magenta)),
        ]).render(area: area, buffer: &buffer)
        // end
    },
    Example(name: "block", width: 38, height: 6) { area, buffer in
        // snippet: block
        Block(title: "Note", borderStyle: .rounded,
              style: Style(fg: .cyan))
            .containing(Paragraph(
                "Text wraps at the words, inside a "
                    + "border with a title.",
                style: Style(fg: .white)))
            .render(area: area, buffer: &buffer)
        // end
    },
    Example(name: "popup", width: 38, height: 9) { area, buffer in
        let backdrop = Paragraph(
            String(repeating: "the view beneath stays where it is ", count: 9),
            style: Style(fg: .brightBlack))
        // snippet: popup
        backdrop.render(area: area, buffer: &buffer)
        Popup(width: 26, height: 5) {
            Block(title: "Branch", borderStyle: .double,
                  style: Style(fg: .yellow))
                .containing(TextInput("fix/plan-wi"))
        }.render(area: area, buffer: &buffer)
        // end
    },
] }

/// The app at the top of the page.
func app(area: Rect, buffer: inout Buffer) {
    // snippet: layout
    let rows = Layout(direction: .vertical, constraints: [
        .fixed(1), .fill, .fixed(3), .fixed(1),
    ]).split(area)

    let columns = Layout(direction: .horizontal, constraints: [
        .percentage(35), .fill,
    ]).split(rows[1])
    // end
    let border = Style(fg: .rgb(90, 130, 142))
    let title = Style(fg: .rgb(240, 194, 75), bold: true)
    Text(" builds", style: Style(fg: .rgb(56, 192, 232), bold: true)).render(area: rows[0], buffer: &buffer)
    Block(title: "Projects", titleStyle: title, borderStyle: .rounded, style: border)
        .containing(ListWidget(
            items: builds.map { status, color, name, _ in
                .init(TextLine([StyledSpan(status + " ", style: Style(fg: color)), StyledSpan(name)]))
            },
            selected: 2, highlightStyle: Style(bg: .rgb(35, 62, 74), bold: true), highlightSymbol: "> "))
        .render(area: columns[0], buffer: &buffer)
    Block(title: "loblolly", titleStyle: title, borderStyle: .rounded, style: border)
        .containing(Table(
            columns: [.init("Step", width: .fill), .init("Result", width: .fixed(8)), .init("Time", width: .fixed(6))],
            rows: [
                .init(["Check out", "ok", "0:02"]), .init(["Build", "ok", "0:41"]),
                .init(["Unit tests", "ok", "0:06"]), .init(["Plan width", "failed", "0:01"], style: Style(fg: .red)),
                .init(["Package", "skipped", "-"], style: Style(fg: .brightBlack)),
            ],
            headerStyle: Style(fg: .brightCyan, bold: true)))
        .render(area: columns[1], buffer: &buffer)
    Block(title: "Progress", titleStyle: title, borderStyle: .rounded, style: border)
        .containing(Gauge(label: "3 of 5 steps ", progress: 0.6, barStyle: Style(fg: .rgb(56, 192, 232))))
        .render(area: rows[2], buffer: &buffer)
    Text(" j/k move   enter open   / search   q quit", style: Style(fg: .brightBlack))
        .render(area: rows[3], buffer: &buffer)
}
