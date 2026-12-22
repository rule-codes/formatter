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

    extension Formatter.Number: Formatter.`Protocol` {
        public typealias Input = Double
        public typealias Output = String
        public typealias Failure = Never

        public func format(_ value: Double) -> String {
            let separators = grouping.map { 120 * $0.separator.utf8.count } ?? 0
            let bound = 350 + Int(clamping: padding) + separators
            guard bound <= 2048 else {
                var buffer: [Byte] = []
                format(value, into: &buffer)
                return String(decoding: buffer, as: UTF8.self)
            }
            return withUnsafeTemporaryAllocation(of: UInt8.self, capacity: bound) { memory in
                var sink = unsafe Sink(base: memory.baseAddress.unsafelyUnwrapped, capacity: memory.count)
                unsafe format(value, into: &sink)
                return unsafe String(decoding: UnsafeBufferPointer(rebasing: memory[..<sink.count]), as: UTF8.self)
            }
        }

        public func format<Buffer: RangeReplaceableCollection>(
            _ value: Double,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            if value.isNaN {
                Self.append("nan", into: &buffer)
                appendSuffix(into: &buffer)
                return
            }
            let negative = value.sign == .minus
            if value.isInfinite {
                if negative { buffer.append(Byte(bitPattern: 0x2D)) }
                Self.append("inf", into: &buffer)
                appendSuffix(into: &buffer)
                return
            }

            var significant = 0
            var integerCount = 0
            var exponent = 0
            var exponentNegative = false
            var seenPoint = false
            var inExponent = false
            var digits = Inline()
            for byte in value.magnitude.description.utf8 {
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
                    digits.append(byte - 48)
                }
            }
            if exponentNegative { exponent = -exponent }
            assemble(
                digits: &digits,
                point: integerCount + exponent + decimalShift,
                negative: negative,
                inexact: false,
                into: &buffer
            )
        }
    }

    extension Formatter.Number {
        static func append<Buffer: RangeReplaceableCollection>(
            _ text: String,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            for byte in text.utf8 { buffer.append(Byte(bitPattern: byte)) }
        }

        func appendSuffix<Buffer: RangeReplaceableCollection>(into buffer: inout Buffer)
        where Buffer.Element == Byte {
            if scale == .percent { buffer.append(Byte(bitPattern: 0x25)) }
        }

        var decimalShift: Int { scale == .percent ? 2 : 0 }

        func assemble<Store: Digits, Buffer: RangeReplaceableCollection>(
            digits: inout Store,
            point: Int,
            negative: Bool,
            inexact: Bool,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            var point = point
            if point <= 0 {
                digits.insertZeros(1 - point)
                point = 1
            }
            if point > digits.count {
                digits.appendZeros(point - digits.count)
            }

            if let fractionDigits = fractionDigits ?? (inexact ? 324 : nil) {
                let kept = point + fractionDigits
                if inexact && digits.count <= kept {
                    digits.appendZeros(kept + 1 - digits.count)
                }
                if digits.count > kept {
                    var nonzero = inexact
                    var restNonzero = false
                    for index in kept..<digits.count where digits[index] != 0 {
                        nonzero = true
                        if index > kept { restNonzero = true }
                    }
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
                                    || restNonzero
                                    || digits[kept - 1] % 2 == 1))

                    @unknown default:
                        preconditionFailure("Unsupported rounding rule")
                    }
                    digits.truncate(to: kept)
                    if increment {
                        var cursor = digits.count
                        while cursor > 0 && digits[cursor - 1] == 9 {
                            cursor -= 1
                            digits[cursor] = 0
                        }
                        if cursor == 0 {
                            digits.insertOne()
                            point += 1
                        } else {
                            digits[cursor - 1] += 1
                        }
                    }
                } else if digits.count < kept {
                    digits.appendZeros(kept - digits.count)
                }
            }
            if self.fractionDigits == nil {
                while digits.count > point && digits.lastDigit == 0 { digits.discardLast() }
            }

            var start = 0
            while point > 1 && start < digits.count && digits[start] == 0 {
                start += 1
                point -= 1
            }
            let width = Int(clamping: padding)
            let pad = Swift.max(0, width - point)
            point += pad

            if negative { buffer.append(Byte(bitPattern: 0x2D)) }
            for index in 0..<point {
                if let grouping, grouping.precedes(index, of: point) {
                    for byte in grouping.separator.utf8 { buffer.append(Byte(bitPattern: byte)) }
                }
                let digit = index < pad ? 0 : digits[start + index - pad]
                buffer.append(Byte(bitPattern: digit + 48))
            }
            if digits.count - start + pad > point {
                buffer.append(Byte(bitPattern: 0x2E))
                for index in point..<(digits.count - start + pad) {
                    buffer.append(Byte(bitPattern: digits[start + index - pad] + 48))
                }
            }
            appendSuffix(into: &buffer)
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
            digits.reserveCapacity(Swift.max(quotient.utf8.count, places + 1) + 8)
            for byte in quotient.utf8 { digits.append(byte - 48) }
            if digits.count <= places {
                digits.insert(contentsOf: repeatElement(UInt8(0), count: places + 1 - digits.count), at: 0)
            }
            var buffer: [Byte] = []
            buffer.reserveCapacity(digits.count + 8)
            assemble(
                digits: &digits,
                point: digits.count - places,
                negative: value.numerator.isNegative,
                inexact: !division.remainder.isZero,
                into: &buffer
            )
            return String(decoding: buffer, as: UTF8.self)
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
