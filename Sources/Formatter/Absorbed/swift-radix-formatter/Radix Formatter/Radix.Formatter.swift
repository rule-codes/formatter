#if Radix
    public import Cardinal
    public import Radix

    extension Radix {

        public struct Formatter {

            @usableFromInline
            let radix: Radix

            @usableFromInline
            let prefixString: String

            @usableFromInline
            let showPrefix: Bool

            public let sign: Sign.Display

            public let minWidth: Int?

            @usableFromInline
            init(
                radix: Radix,
                prefix: String,
                showPrefix: Bool = false,
                sign: Sign.Display = .automatic,
                minWidth: Int? = nil
            ) {
                self.radix = radix
                self.prefixString = prefix
                self.showPrefix = showPrefix
                self.sign = sign
                self.minWidth = minWidth
            }
        }
    }

    extension Radix.Formatter: Sendable {}
#endif

#if Radix
    public import Radix

    extension Radix.Formatter {

        @inlinable
        public var prefix: Self {
            .init(
                radix: radix,
                prefix: prefixString,
                showPrefix: true,
                sign: sign,
                minWidth: minWidth
            )
        }

        @inlinable
        public func sign(_ strategy: Sign.Display) -> Self {
            .init(
                radix: radix,
                prefix: prefixString,
                showPrefix: showPrefix,
                sign: strategy,
                minWidth: minWidth
            )
        }

        @inlinable
        public func padded(width: Cardinal) -> Self {
            .init(
                radix: radix,
                prefix: prefixString,
                showPrefix: showPrefix,
                sign: sign,
                minWidth: Int(clamping: width)
            )
        }
    }

#endif

#if Radix
    public import Radix

    extension Radix.Formatter {

        @inlinable
        public func format<T: Swift::BinaryInteger>(_ value: T) -> String {
            render(value)
        }
    }

    extension Radix.Formatter {

        @usableFromInline
        func render<T: Swift::BinaryInteger>(_ value: T) -> String {
            let base = T.Magnitude(radix.base)
            let magnitude = value.magnitude
            let width = minWidth ?? 0
            let capacity =
                max(magnitude.bitWidth, width) * radix.widestDigit + (showPrefix ? prefixString.utf8.count : 0) + 1

            return String(unsafeUninitializedCapacity: capacity) { buffer in
                var count = 0
                func write(_ unit: UInt8) {
                    unsafe buffer[count] = unit
                    count += 1
                }

                var rest = magnitude
                var digits = 0
                repeat {
                    let remainder = Int(rest % base)
                    guard let glyph = radix.digit(at: Ordinal(UInt(bitPattern: remainder))) else {
                        preconditionFailure("A remainder below the base has a digit")
                    }
                    for unit in glyph.utf8.reversed() { write(unit) }
                    digits += 1
                    rest /= base
                } while rest > 0

                for _ in 0..<max(0, width - digits) { write(UInt8(ascii: "0")) }
                if showPrefix {
                    for unit in prefixString.utf8.reversed() { write(unit) }
                }
                if value < 0 {
                    write(UInt8(ascii: "-"))
                } else if sign.shouldAlwaysShowSign {
                    write(UInt8(ascii: "+"))
                }

                var written = unsafe UnsafeMutableBufferPointer(rebasing: buffer[..<count])
                unsafe written.reverse()
                return count
            }
        }
    }
#endif

#if Radix
    public import Radix

    extension Radix.Formatter {

        public init(sign: Sign.Display = .automatic, width: Cardinal? = nil) {
            self.init(
                radix: .decimal,
                prefix: "",
                showPrefix: false,
                sign: sign,
                minWidth: width.map { Int(clamping: $0) }
            )
        }
    }
#endif

#if Radix
    public import Radix

    extension Radix.Formatter {

        @inlinable
        public static var decimal: Self {
            .init(radix: .decimal, prefix: "")
        }

        @inlinable
        public static var number: Self { .decimal }

        @inlinable
        public static var base2: Self {
            .init(radix: .binary, prefix: "0b")
        }

        @inlinable
        public static var bits: Self { .base2 }

        @inlinable
        public static var octal: Self {
            .init(radix: .octal, prefix: "0o")
        }

        @inlinable
        public static var hex: Self {
            .init(radix: .hexadecimal, prefix: "0x")
        }
    }
#endif
