#if Byte
    public import Cardinal

    extension Byte.Size {

        public struct Formatter<Count>: Sendable, Formatter::Formatter.`Protocol`
        where Count: BinaryInteger {

            @usableFromInline
            let scale: Byte.Size.Scale

            @usableFromInline
            let precision: Int

            @usableFromInline
            let separator: String

            @inlinable
            public init(scale: Byte.Size.Scale, precision: Cardinal = 1, separator: String = " ") {
                self.scale = scale
                self.precision = Int(clamping: precision)
                self.separator = separator
            }
        }
    }

    extension Byte.Size.Formatter {

        public typealias Input = Count

        public typealias Output = String

        public typealias Failure = Never

        @inlinable
        public func format(_ value: Count) -> String {
            let magnitude = value.magnitude
            var divisor: Count.Magnitude = 1
            var symbol = ""
            for tier in scale.tiers {
                guard let size = Self.size(of: tier, in: scale.base, within: magnitude) else { break }
                divisor = size
                symbol = tier.symbol
            }

            let parts = magnitude.quotientAndRemainder(dividingBy: divisor)
            var text = (value < 0 ? "-" : "") + String(parts.quotient, radix: 10)
            if precision > 0 {
                text += "."
                var rest = parts.remainder
                for _ in 0..<precision { text += String(Self.nextDigit(of: &rest, over: divisor)) }
            }
            return text + separator + symbol + scale.unitSymbol
        }

        @inlinable
        static func size(
            of tier: Byte.Size.Scale.Tier,
            in base: Byte.Size.Scale.Base,
            within magnitude: Count.Magnitude
        ) -> Count.Magnitude? {
            guard let factor = Count.Magnitude(exactly: base.factor) else { return nil }
            var size: Count.Magnitude = 1
            var exponent = tier.exponent
            while exponent > 0 {
                guard size <= magnitude / factor else { return nil }
                size *= factor
                exponent = exponent.subtract.saturating(.one)
            }
            guard size <= magnitude else { return nil }
            return size
        }

        @inlinable
        static func nextDigit(of rest: inout Count.Magnitude, over divisor: Count.Magnitude) -> Int {
            let step = rest
            let room = divisor - step
            var digit = 0
            rest = 0
            for _ in 0..<10 {
                if rest >= room {
                    rest -= room
                    digit += 1
                } else {
                    rest += step
                }
            }
            return digit
        }
    }

    extension Byte.Size.Formatter: Swift.Hashable where Count: Swift.Hashable {}
#endif
