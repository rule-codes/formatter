#if Number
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
                precondition(
                    fractionDigits.map { $0 <= 324 } ?? true,
                    "fractionDigits must be between 0 and 324"
                )
                precondition(padding > 0, "padding must be at least 1")
                self.fractionDigits = fractionDigits.map { Int(clamping: $0) }
                self.rounding = rounding
                self.scale = scale
                self.padding = padding
                self.grouping = grouping
            }
        }
    }

    extension Formatter.Number {
        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: .init(fractionDigits: Cardinal(UInt($0)))")
        public init(fractionDigits: (some BinaryInteger)?) {
            self.init(fractionDigits: fractionDigits.map { Cardinal(UInt($0)) })
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: .init(fractionDigits: Cardinal(UInt($0)), rounding: $1)")
        public init(fractionDigits: (some BinaryInteger)?, rounding: FloatingPointRoundingRule) {
            self.init(fractionDigits: fractionDigits.map { Cardinal(UInt($0)) }, rounding: rounding)
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: .init(fractionDigits: Cardinal(UInt($0)), scale: $1)")
        public init(fractionDigits: (some BinaryInteger)?, scale: Scale) {
            self.init(fractionDigits: fractionDigits.map { Cardinal(UInt($0)) }, scale: scale)
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: .init(fractionDigits: Cardinal(UInt($0)), padding: $1)")
        public init(fractionDigits: (some BinaryInteger)?, padding: Cardinal) {
            self.init(fractionDigits: fractionDigits.map { Cardinal(UInt($0)) }, padding: padding)
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: .init(fractionDigits: Cardinal(UInt($0)), grouping: $1)")
        public init(fractionDigits: (some BinaryInteger)?, grouping: Grouping?) {
            self.init(fractionDigits: fractionDigits.map { Cardinal(UInt($0)) }, grouping: grouping)
        }

        @_disfavoredOverload
        @available(
            *,
            deprecated,
            message: "rewrite: .init(fractionDigits: Cardinal(UInt($0)), rounding: $1, scale: $2, padding: $3, grouping: $4)"
        )
        public init(
            fractionDigits: (some BinaryInteger)?,
            rounding: FloatingPointRoundingRule,
            scale: Scale,
            padding: Cardinal,
            grouping: Grouping?
        ) {
            self.init(
                fractionDigits: fractionDigits.map { Cardinal(UInt($0)) },
                rounding: rounding,
                scale: scale,
                padding: padding,
                grouping: grouping
            )
        }
    }

    extension Formatter.Number: Formatter.`Protocol` {
        public typealias Input = Double
        public typealias Output = String
        public typealias Failure = Never

        public func format(_ value: Double) -> String {
            if value.isNaN { return "nan" + suffix }
            let negative = value.sign == .minus
            if value.isInfinite { return (negative ? "-" : "") + "inf" + suffix }

            let text = String(value.magnitude)
            var significant = 0
            var integerCount = 0
            var exponent = 0
            var exponentNegative = false
            var seenPoint = false
            var inExponent = false
            for byte in text.utf8 {
                if inExponent {
                    if byte == 45 {
                        exponentNegative = true
                    } else if byte != 43 {
                        exponent = exponent * 10 + Int(byte - 48)
                    }
                } else if byte == 101 {
                    inExponent = true
                } else if byte == 46 {
                    seenPoint = true
                } else {
                    significant += 1
                    if !seenPoint { integerCount += 1 }
                }
            }
            if exponentNegative { exponent = -exponent }
            let point = integerCount + exponent + decimalShift
            var digits: [UInt8] = []
            digits.reserveCapacity(capacity(digits: significant, point: point, inexact: false))
            for byte in text.utf8 {
                if byte == 101 { break }
                if byte != 46 { digits.append(byte - 48) }
            }
            return assemble(digits: &digits, point: point, negative: negative, inexact: false)
        }
    }

    extension Formatter.Number {
        var suffix: String { scale == .percent ? "%" : "" }

        var decimalShift: Int { scale == .percent ? 2 : 0 }

        func capacity(digits count: Int, point: Int, inexact: Bool) -> Int {
            let fraction = fractionDigits ?? (inexact ? 324 : 0)
            let width = Int(clamping: padding)
            return Swift.max(count, point, 1) + Swift.max(0, 1 - point) + fraction + width + 2
        }

        func assemble(digits: inout [UInt8], point: Int, negative: Bool, inexact: Bool) -> String {
            var point = point
            if point <= 0 {
                digits.insert(contentsOf: repeatElement(UInt8(0), count: 1 - point), at: 0)
                point = 1
            }
            if point > digits.count {
                digits.append(contentsOf: repeatElement(UInt8(0), count: point - digits.count))
            }

            if let fractionDigits = fractionDigits ?? (inexact ? 324 : nil) {
                let kept = point + fractionDigits
                if inexact && digits.count <= kept {
                    digits.append(contentsOf: repeatElement(UInt8(0), count: kept + 1 - digits.count))
                }
                if digits.count > kept {
                    let discarded = digits[kept...]
                    let nonzero = inexact || discarded.contains { $0 != 0 }
                    let increment: Bool
                    switch rounding {
                    case .towardZero: increment = false
                    case .awayFromZero: increment = nonzero
                    case .up: increment = !negative && nonzero
                    case .down: increment = negative && nonzero
                    case .toNearestOrAwayFromZero: increment = digits[kept] >= 5

                    case .toNearestOrEven:
                        increment =
                            digits[kept] > 5
                            || (digits[kept] == 5
                                && (inexact
                                    || discarded.dropFirst().contains { $0 != 0 }
                                    || digits[kept - 1] % 2 == 1))

                    @unknown default:
                        preconditionFailure("Unsupported rounding rule")
                    }
                    digits.removeSubrange(kept...)
                    if increment {
                        var cursor = digits.count
                        while cursor > 0 && digits[cursor - 1] == 9 {
                            cursor -= 1
                            digits[cursor] = 0
                        }
                        if cursor == 0 {
                            digits.insert(1, at: 0)
                            point += 1
                        } else {
                            digits[cursor - 1] += 1
                        }
                    }
                } else if digits.count < kept {
                    digits.append(contentsOf: repeatElement(UInt8(0), count: kept - digits.count))
                }
            }
            if self.fractionDigits == nil {
                while digits.count > point && digits.last == 0 { digits.removeLast() }
            }

            while point > 1 && digits.first == 0 {
                digits.removeFirst()
                point -= 1
            }
            let width = Int(clamping: padding)
            if point < width {
                digits.insert(contentsOf: repeatElement(UInt8(0), count: width - point), at: 0)
                point = width
            }
            var length = digits.count + (negative ? 1 : 0) + (digits.count > point ? 1 : 0) + suffix.utf8.count
            if let grouping {
                length += grouping.separators(in: point) * grouping.separator.utf8.count
            }
            var result = ""
            result.reserveCapacity(length)
            if negative { result.append("-") }
            for index in 0..<point {
                if let grouping, grouping.precedes(index, of: point) {
                    result.append(grouping.separator)
                }
                result.unicodeScalars.append(Unicode.Scalar(digits[index] + 48))
            }
            if digits.count > point {
                result.append(".")
                for index in point..<digits.count {
                    result.unicodeScalars.append(Unicode.Scalar(digits[index] + 48))
                }
            }
            result.append(suffix)
            return result
        }
    }

    extension Formatter.Number {
        @_disfavoredOverload
        public func format(_ value: Rational) -> String {
            var magnitude = value.numerator.absolute
            if decimalShift > 0 {
                magnitude *= Integer("1" + String(repeating: "0", count: decimalShift)) ?? .one
            }
            let places: Int
            if let fractionDigits {
                places = fractionDigits + 1
            } else {
                var rest = value.denominator
                var twos = 0
                var fives = 0
                while !rest.isOdd {
                    rest = Self.divide(rest, by: 2).quotient
                    twos += 1
                }
                while true {
                    let division = Self.divide(rest, by: 5)
                    guard division.remainder.isZero else { break }
                    rest = division.quotient
                    fives += 1
                }
                places = rest == .one ? max(twos, fives) : 325
            }
            guard let scale = Integer("1" + String(repeating: "0", count: places)) else {
                preconditionFailure("A power of ten is an integer")
            }
            let division = Self.divide(magnitude * scale, by: value.denominator)
            let quotient = division.quotient.description
            var digits: [UInt8] = []
            digits.reserveCapacity(
                capacity(digits: Swift.max(quotient.utf8.count, places + 1), point: 0, inexact: !division.remainder.isZero)
            )
            for byte in quotient.utf8 { digits.append(byte - 48) }
            if digits.count <= places {
                digits.insert(contentsOf: repeatElement(UInt8(0), count: places + 1 - digits.count), at: 0)
            }
            return assemble(
                digits: &digits,
                point: digits.count - places,
                negative: value.numerator.isNegative,
                inexact: !division.remainder.isZero
            )
        }

        private static func divide(_ dividend: Integer, by divisor: Integer) -> (quotient: Integer, remainder: Integer) {
            do {
                return try dividend.quotientAndRemainder(dividingBy: divisor)
            } catch {
                preconditionFailure("The divisor is positive")
            }
        }
    }
#endif
