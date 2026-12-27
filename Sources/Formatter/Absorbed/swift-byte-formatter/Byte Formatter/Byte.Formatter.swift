#if Byte
    public import Byte

    public import Radix

    extension Byte {

        public struct Formatter: Sendable, Formatter::Formatter.`Protocol` {

            @usableFromInline
            let radix: Radix

            @inlinable
            public init(radix: Radix = .hexadecimal) {
                self.radix = radix
            }
        }
    }

    extension Byte.Formatter {

        public typealias Input = Byte

        public typealias Output = String

        public typealias Failure = Never

        @inlinable
        public func format(_ value: Byte) -> String {
            let width = self.width
            return Formatter::Formatter.Text.written(capacity: width, isReversed: true) { text in
                let base = max(2, UInt(clamping: radix.base))
                var rest = UInt(value.underlying)
                for _ in 0..<width {
                    if let glyph = radix.digit(at: Ordinal(rest % base)) {
                        for unit in glyph.utf8.reversed() { text.append(unit) }
                    }
                    rest /= base
                }
            }
        }

        @usableFromInline
        var width: Int {
            let base = max(2, UInt(clamping: radix.base))
            var width = 1
            var ceiling = UInt(UInt8.max)
            while ceiling >= base {
                ceiling /= base
                width += 1
            }
            return width
        }
    }

    extension Byte.Formatter {

        public static let hexadecimal = Self(radix: .hexadecimal)
    }

    extension Byte.Formatter: Swift.Hashable {}
#endif
