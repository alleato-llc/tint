#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

public final class ANSITerminal: TerminalBackend, @unchecked Sendable {
    private var originalTermios: termios?
    private var previousBuffer: Buffer?
    private var lastSize: Size?

    private let colorDepth: ColorDepth

    /// - Parameter colorDepth: What the terminal can show. Detected from the
    ///   environment when not given.
    public init(colorDepth: ColorDepth? = nil) {
        self.colorDepth = colorDepth ?? .detected()
    }

    public var size: Size {
        var ws = winsize()
        if ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == 0 {
            return Size(width: Int(ws.ws_col), height: Int(ws.ws_row))
        }
        return Size(width: 80, height: 24)
    }

    public func enableRawMode() {
        var raw = termios()
        tcgetattr(STDIN_FILENO, &raw)
        originalTermios = raw
        raw.c_lflag &= ~tcflag_t(ECHO | ICANON | ISIG | IEXTEN)
        raw.c_iflag &= ~tcflag_t(IXON | ICRNL | BRKINT | INPCK | ISTRIP)
        raw.c_oflag &= ~tcflag_t(OPOST)
        raw.c_cc.6 = 1   // VMIN
        raw.c_cc.5 = 0   // VTIME
        tcsetattr(STDIN_FILENO, TCSAFLUSH, &raw)
    }

    public func disableRawMode() {
        if var original = originalTermios {
            tcsetattr(STDIN_FILENO, TCSAFLUSH, &original)
            originalTermios = nil
        }
    }

    public func enterAlternateScreen() {
        forgetScreen()
        writeOutput("\u{1b}[?1049h")
        // Enable SGR mouse mode (scroll wheel events)
        writeOutput("\u{1b}[?1000h\u{1b}[?1006h")
    }

    /// The next frame is drawn in full. The alternate screen starts out empty,
    /// also when an app comes back to it after another program had the terminal.
    func forgetScreen() {
        previousBuffer = nil
        lastSize = nil
    }

    public func exitAlternateScreen() {
        // Disable mouse tracking
        writeOutput("\u{1b}[?1006l\u{1b}[?1000l")
        writeOutput("\u{1b}[?1049l")
    }

    public func hideCursor() {
        writeOutput("\u{1b}[?25l")
    }

    public func showCursor() {
        writeOutput("\u{1b}[?25h")
    }

    public func draw(_ buffer: Buffer) {
        writeOutput(frame(for: buffer))
    }

    /// The bytes that turn what is on screen into `buffer`: only cells that
    /// changed, moving the cursor only where writing did not already leave it.
    func frame(for buffer: Buffer) -> [UInt8] {
        var output: [UInt8] = []
        var lastStyle: Style?
        /// Where the cursor is known to be, if it is.
        var cursor: Position?

        let currentSize = Size(width: buffer.area.width, height: buffer.area.height)
        if lastSize != currentSize {
            // Terminal resized — clear screen and discard stale buffer
            output += "\u{1b}[2J".utf8
            previousBuffer = nil
            lastSize = currentSize
        }

        for y in buffer.area.y..<buffer.area.bottom {
            for x in buffer.area.x..<buffer.area.right {
                let cell = buffer[x, y]
                if let previousBuffer, previousBuffer[x, y] == cell { continue }

                if cursor != Position(x: x, y: y) {
                    output += "\u{1b}[\(y + 1);\(x + 1)H".utf8
                }
                if cell.style != lastStyle {
                    cell.style.appendSequence(to: &output, depth: colorDepth)
                    lastStyle = cell.style
                }
                output += cell.character.utf8
                cursor = Self.isOneColumn(cell.character) ? Position(x: x + 1, y: y) : nil
            }
        }

        if !output.isEmpty { output += "\u{1b}[0m".utf8 }
        previousBuffer = buffer
        return output
    }

    /// Whether every terminal moves the cursor one column for this character:
    /// ASCII, Latin letters, lines, blocks and braille. Others can be wide, or
    /// taken for wide.
    private static func isOneColumn(_ character: Character) -> Bool {
        let scalars = character.unicodeScalars
        guard let scalar = scalars.first, scalars.count == 1 else { return false }
        return switch scalar.value {
        case 0x20...0x7E, 0xC0...0x17F, 0x2500...0x259F, 0x2800...0x28FF: true
        default: false
        }
    }

    public func flush() {
        fflush(stdout)
    }

    private func writeOutput(_ str: String) {
        writeOutput(Array(str.utf8))
    }

    private func writeOutput(_ output: [UInt8]) {
        // A write to a terminal can stop part-way, and dropping the rest would
        // leave half a frame on screen.
        var bytes = output[...]
        while !bytes.isEmpty {
            let written = bytes.withUnsafeBytes { write(STDOUT_FILENO, $0.baseAddress, $0.count) }
            if written > 0 {
                bytes = bytes.dropFirst(written)
            } else if errno == EAGAIN {
                usleep(1_000)
            } else if errno != EINTR {
                return
            }
        }
    }
}
