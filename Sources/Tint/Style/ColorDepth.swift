import Foundation

/// How many colors a terminal can show.
public enum ColorDepth: Sendable, Equatable {
    case ansi256
    case trueColor

    /// Terminals that show 24-bit color say so in `COLORTERM`. One that does not
    /// may print something unrelated for an `.rgb` color, so the default is the
    /// 256-color palette.
    public static func detected(
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> ColorDepth {
        switch environment["COLORTERM"]?.lowercased() {
        case "truecolor", "24bit": return .trueColor
        default: return .ansi256
        }
    }
}

extension Color {
    /// The closest color a terminal of this depth can show. Only `.rgb` changes.
    public func reduced(to depth: ColorDepth) -> Color {
        guard depth == .ansi256, case let .rgb(r, g, b) = self else { return self }

        func distance(_ x: Int, _ y: Int, _ z: Int) -> Int {
            let (dr, dg, db) = (Int(r) - x, Int(g) - y, Int(b) - z)
            return dr * dr + dg * dg + db * db
        }

        // 16-231 is a 6x6x6 cube, 232-255 a ramp of grays.
        let levels = [0, 95, 135, 175, 215, 255]
        func nearest(_ value: UInt8) -> Int {
            levels.indices.min { abs(levels[$0] - Int(value)) < abs(levels[$1] - Int(value)) } ?? 0
        }
        let (cr, cg, cb) = (nearest(r), nearest(g), nearest(b))
        let cube = distance(levels[cr], levels[cg], levels[cb])

        let step = min(23, max(0, ((Int(r) + Int(g) + Int(b)) / 3 - 3) / 10))
        let gray = 8 + step * 10

        return distance(gray, gray, gray) < cube
            ? .ansi256(UInt8(232 + step))
            : .ansi256(UInt8(16 + 36 * cr + 6 * cg + cb))
    }
}
