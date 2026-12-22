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
            return String(unsafeUninitializedCapacity: width * radix.widestDigit) { buffer in
                var n = Int(value.underlying)
                var count = 0
                for _ in 0..<width {
                    guard let glyph = radix.digit(at: Ordinal(UInt(bitPattern: n % radix.base))) else {
                        preconditionFailure("A remainder below the base has a digit")
                    }
                    for unit in glyph.utf8.reversed() {
                        unsafe buffer[count] = unit
                        count += 1
                    }
                    n /= radix.base
                }
                var written = unsafe UnsafeMutableBufferPointer(rebasing: buffer[..<count])
                unsafe written.reverse()
                return count
            }
        }

        @usableFromInline
        var width: Int {
            var width = 1
            var ceiling = Int(UInt8.max)
            while ceiling >= radix.base {
                ceiling /= radix.base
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
