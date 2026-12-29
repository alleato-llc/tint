import Tint

@main
struct Counter {
    static func main() {
        let app = Application()
        var count = 0

        app.run(render: { area, buffer in
            Text("Pressed \(count) times", style: Style(fg: .cyan, bold: true))
                .render(area: area, buffer: &buffer)
        }, onKey: { key in
            switch key {
            case .char("q"), .ctrlC: app.quit()
            case .char(" "): count += 1
            default: break
            }
        })
    }
}
