import Testing

@testable import Formatter

@Suite
struct `Formatter.Text Tests` {
    static func alphabet(capacity: Int, isReversed: Bool) -> String {
        Formatter.Text.written(capacity: capacity, isReversed: isReversed) { text in
            for unit in UInt8(ascii: "a")...UInt8(ascii: "z") { text.append(unit) }
        }
    }

    @Test(arguments: [0, 1, 25, 26, 27, 100])
    func `Text is written whole whatever capacity was guessed`(capacity: Int) {
        #expect(Self.alphabet(capacity: capacity, isReversed: false) == "abcdefghijklmnopqrstuvwxyz")
        #expect(Self.alphabet(capacity: capacity, isReversed: true) == "zyxwvutsrqponmlkjihgfedcba")
    }

    @Test
    func `A size that does not fit is the largest one`() {
        #expect(Formatter.Text.size(3, of: 4, and: 5) == 17)
        #expect(Formatter.Text.size(1, of: .max - 1, and: 1) == .max)
        #expect(Formatter.Text.size(1, of: .max, and: 1) == .max)
        #expect(Formatter.Text.size(.max, of: 3, and: 0) == .max)
    }
}
