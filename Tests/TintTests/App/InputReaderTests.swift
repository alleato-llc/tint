import Testing
@testable import Tint

@Suite struct InputReaderTests {
    private func keys(_ text: String) -> [Key] {
        let bytes = Array(text.utf8)
        var index = 0
        var keys: [Key] = []
        while index < bytes.count { keys.append(InputReader.parseKey(bytes: bytes, index: &index)) }
        return keys
    }

    @Test func homeAndEndInBothForms() {
        #expect(keys("\u{1b}[H\u{1b}[F") == [.home, .end])
        #expect(keys("\u{1b}[1~\u{1b}[4~") == [.home, .end])
        #expect(keys("\u{1b}[7~\u{1b}[8~") == [.home, .end])
    }

    @Test func aBurstOfWheelEventsIsOnlyWheelEvents() {
        let burst = String(repeating: "\u{1b}[<65;120;40M", count: 50)
        #expect(keys(burst) == Array(repeating: .scrollDown, count: 50))
    }
}
