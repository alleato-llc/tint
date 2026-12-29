import Foundation
import Tint

// Usage: swift run --package-path site/gallery gallery <folder>
guard CommandLine.arguments.count == 2 else {
    print("Say which folder to write to.")
    exit(1)
}
let folder = URL(filePath: CommandLine.arguments[1])

/// The named colors are the terminal's own to choose; these are what the page's has.
func css(_ color: Color) -> String? {
    switch color {
    case .default: nil
    case .black: "#0c151a"
    case .red: "#e5786d"
    case .green: "#8cc265"
    case .yellow: "#f0c24b"
    case .blue: "#5aa9e6"
    case .magenta: "#c792ea"
    case .cyan: "#38c0e8"
    case .white: "#d5dfe1"
    case .brightBlack: "#6f878e"
    case .brightCyan: "#7fdcf5"
    case .rgb(let r, let g, let b): String(format: "#%02x%02x%02x", r, g, b)
    default: fatalError("No color chosen for \(color)")
    }
}

func css(_ style: Style) -> String {
    var (fg, bg) = (css(style.fg), css(style.bg))
    if style.reversed { (fg, bg) = (bg ?? "#0c151a", fg ?? "#d5dfe1") }
    return [fg.map { "color:\($0)" }, bg.map { "background:\($0)" },
            style.bold ? "font-weight:700" : nil, style.dim ? "opacity:.65" : nil]
        .compactMap { $0 }.joined(separator: ";")
}

func html(_ buffer: Buffer) -> String {
    (0..<buffer.area.height).map { y in
        var line = ""
        var last: Style?
        for x in 0..<buffer.area.width {
            let cell = buffer[x, y]
            if cell.style != last {
                if last != nil { line += "</span>" }
                line += "<span style=\"\(css(cell.style))\">"
                last = cell.style
            }
            let text = ["&": "&amp;", "<": "&lt;"][cell.character] ?? String(cell.character)
            line += cell.character.isASCII ? text : "<i>\(text)</i>"
        }
        return line + "</span>"
    }.joined(separator: "\n")
}

for example in examples + [Example(name: "app", width: 84, height: 14, draw: app)] {
    var buffer = Buffer(area: Rect(x: 0, y: 0, width: example.width, height: example.height))
    example.draw(buffer.area, &buffer)
    let file = folder.appending(path: "\(example.name).html")
    try html(buffer).write(to: file, atomically: true, encoding: .utf8)
}
