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

        @inlinable
        static func split<M: Swift::BinaryInteger>(_ rest: M, by base: M?) -> (quotient: M, remainder: M) {
            guard let base, base > 0 else { return (0, rest) }
            return rest.quotientAndRemainder(dividingBy: base)
        }

        @inlinable
        func render<T: Swift::BinaryInteger>(_ value: T) -> String {
            let magnitude = value.magnitude
            let width = minWidth ?? 0
            let capacity = Formatter::Formatter.Text.size(
                1,
                of: max(magnitude.bitWidth, width),
                and: prefixString.utf8.count &+ 1
            )

            return Formatter::Formatter.Text.written(capacity: capacity, isReversed: true) { text in
                let base = T.Magnitude(exactly: radix.base)
                var rest = magnitude
                var digits = 0
                repeat {
                    let parts = Self.split(rest, by: base)
                    if let glyph = radix.digit(at: Ordinal(UInt(clamping: parts.remainder))) {
                        for unit in glyph.utf8.reversed() { text.append(unit) }
                    }
                    digits += 1
                    rest = parts.quotient
                } while rest > 0

                while digits < width {
                    text.append(UInt8(ascii: "0"))
                    digits += 1
                }
                if showPrefix {
                    for unit in prefixString.utf8.reversed() { text.append(unit) }
                }
                if value < 0 {
                    text.append(UInt8(ascii: "-"))
                } else if sign.shouldAlwaysShowSign {
                    text.append(UInt8(ascii: "+"))
                }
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
