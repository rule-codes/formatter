#if Number
    public import Byte
    public import Cardinal
    public import Rational

    extension Formatter {
        public struct Number: Sendable {
            public let fractionDigits: Int?
            public let rounding: FloatingPointRoundingRule
            public let scale: Scale

            public let padding: Cardinal

            public let grouping: Grouping?

            public init(
                fractionDigits: Cardinal? = nil,
                rounding: FloatingPointRoundingRule = .toNearestOrAwayFromZero,
                scale: Scale = .number,
                padding: Cardinal = 1,
                grouping: Grouping? = nil
            ) {
                self.fractionDigits = fractionDigits.map { Int(clamping: $0) }
                self.rounding = rounding
                self.scale = scale
                self.padding = padding
                self.grouping = grouping
            }
        }
    }

    extension Formatter.Number: Formatter.`Protocol` {
        public typealias Input = Double
        public typealias Output = String
        public typealias Failure = Never

        public func format(_ value: Double) -> String {
            guard value.isFinite else { return word(for: value) }
            let scan = Scan(value)
            let digits = scan.digits.span
            return text(digits, in: Layout(self, digits: digits, count: scan.count, point: scan.point &+ shift, negative: value.sign == .minus))
        }

        public func format<Buffer: RangeReplaceableCollection>(
            _ value: Double,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            guard value.isFinite else {
                for unit in word(for: value).utf8 { buffer.append(Byte(bitPattern: unit)) }
                return
            }
            let scan = Scan(value)
            let digits = scan.digits.span
            Layout(self, digits: digits, count: scan.count, point: scan.point &+ shift, negative: value.sign == .minus)
                .write(digits, grouping: grouping, scale: scale, to: &buffer) { $0.append(Byte(bitPattern: $1)) }
        }
    }

    extension Formatter.Number {
        private var shift: Int { scale == .percent ? 2 : 0 }

        private func word(for value: Double) -> String {
            let word = value.isNaN ? "nan" : value < 0 ? "-inf" : "inf"
            return scale == .percent ? word + "%" : word
        }

        @inline(__always)
        private func text(_ digits: Span<UInt8>, in layout: Layout) -> String {
            let (grouping, scale) = (grouping, scale)
            return Formatter.Text.written(capacity: layout.capacity(grouping: grouping)) { text in
                layout.write(digits, grouping: grouping, scale: scale, to: &text) { $0.append($1) }
            }
        }
    }

    extension Formatter.Number {
        @_disfavoredOverload
        public func format(_ value: Rational) -> String {
            var places = fractionDigits.map { min($0, .max &- 1) &+ 1 } ?? value.denominator.length
            do throws(Integer.Error) {
                var division = try divide(value, places: places)
                if fractionDigits == nil && !division.remainder.isZero {
                    places = 325
                    division = try divide(value, places: places)
                }
                let quotient = division.quotient.description
                let digits = quotient.utf8.span
                return text(
                    digits,
                    in: Layout(
                        self,
                        digits: digits,
                        count: digits.count,
                        point: digits.count &- places,
                        negative: value.numerator.isNegative,
                        inexact: !division.remainder.isZero
                    )
                )
            } catch {
                return word(for: .nan)
            }
        }

        private func divide(
            _ value: Rational,
            places: Int
        ) throws(Integer.Error) -> (quotient: Integer, remainder: Integer) {
            try (value.numerator.absolute * Integer(10).power(places &+ shift))
                .quotientAndRemainder(dividingBy: value.denominator)
        }
    }

    extension Formatter.Number: Swift.Hashable {}
#endif
