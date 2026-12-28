import Testing
@testable import Tint

@Suite struct ColorDepthTests {
    @Test func detection() {
        #expect(ColorDepth.detected(environment: ["COLORTERM": "truecolor"]) == .trueColor)
        #expect(ColorDepth.detected(environment: ["COLORTERM": "24bit"]) == .trueColor)
        #expect(ColorDepth.detected(environment: ["TERM": "xterm-256color"]) == .ansi256)
    }

    @Test func rgbBecomesTheNearestPaletteEntry() {
        #expect(Color.rgb(255, 0, 0).reduced(to: .ansi256) == .ansi256(196))
        #expect(Color.rgb(0, 0, 0).reduced(to: .ansi256) == .ansi256(16))
        #expect(Color.rgb(255, 255, 255).reduced(to: .ansi256) == .ansi256(231))
        #expect(Color.rgb(30, 30, 30).reduced(to: .ansi256) == .ansi256(234))
    }

    @Test func everythingElseIsUntouched() {
        #expect(Color.rgb(1, 2, 3).reduced(to: .trueColor) == .rgb(1, 2, 3))
        #expect(Color.cyan.reduced(to: .ansi256) == .cyan)
        #expect(Color.default.reduced(to: .ansi256) == .default)
    }
}
