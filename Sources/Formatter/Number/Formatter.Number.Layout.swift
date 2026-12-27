#if Number
    extension Formatter.Number {
        struct Layout {
            private let negative: Bool
            private let point: Int
            private var end: Int
            private var raised = false
            private var integer = 1
            private var width = 1
            private var fraction = 0
        }
    }

    extension Formatter.Number.Layout {
        @inline(__always)
        init(
            _ number: borrowing Formatter.Number,
            digits: Span<UInt8>,
            count: Int,
            point: Int,
            negative: Bool,
            inexact: Bool = false
        ) {
            self.init(negative: negative, point: point, end: count)
            if let places = number.fractionDigits ?? (inexact ? 324 : nil), places < count &- point {
                round(digits, to: point &+ places, by: number.rounding, inexact: inexact)
            }

            var start = min(end, 0)
            while start < point &- 1 && digit(at: start, in: digits) == 48 { start &+= 1 }
            integer = point &- min(start, point &- 1)
            width = max(Int(clamping: number.padding), integer)

            if let places = number.fractionDigits {
                fraction = places
            } else {
                var last = end &+ 1
                while last > point && digit(at: last &- 1, in: digits) == 48 { last &-= 1 }
                fraction = max(0, last &- point)
            }
        }

        private init(negative: Bool, point: Int, end: Int) {
            self.negative = negative
            self.point = point
            self.end = end
        }

        private mutating func round(
            _ digits: Span<UInt8>,
            to kept: Int,
            by rule: FloatingPointRoundingRule,
            inexact: Bool
        ) {
            var beyond = inexact
            var index = end &- 1
            while index > kept && !beyond {
                beyond = digit(at: index, in: digits) != 48
                index &-= 1
            }
            let odd = Double(digit(at: kept &- 1, in: digits) & 1)
            let sample = odd + Double(digit(at: kept, in: digits) & 15) / 10 + (beyond ? 0.01 : 0)
            raised = (negative ? -sample : sample).rounded(rule).magnitude > sample
            end = kept
            if raised {
                repeat { end &-= 1 } while Self.read(digits, at: end) == 57
            }
        }

        @inline(__always)
        private static func read(_ digits: Span<UInt8>, at index: Int) -> UInt8 {
            index >= 0 && index < digits.count ? digits[index] : 48
        }

        @inline(__always)
        private func digit(at index: Int, in digits: Span<UInt8>) -> UInt8 {
            if index < end { return Self.read(digits, at: index) }
            return raised && index == end ? Self.read(digits, at: index) &+ 1 : 48
        }
    }

    extension Formatter.Number.Layout {
        @inline(__always)
        func capacity(grouping: Formatter.Number.Grouping?) -> Int {
            let digits = Formatter.Text.size(1, of: width, and: Formatter.Text.size(1, of: fraction, and: 3))
            return Formatter.Text.size(
                grouping?.separators(in: width) ?? 0,
                of: grouping?.separator.utf8.count ?? 0,
                and: digits
            )
        }

        @inline(__always)
        func write<Output>(
            _ digits: Span<UInt8>,
            grouping: Formatter.Number.Grouping?,
            scale: Formatter.Number.Scale,
            to output: inout Output,
            by put: (inout Output, UInt8) -> Void
        ) {
            if negative { put(&output, 45) }
            var remaining = width
            while remaining > 0 {
                if let grouping, remaining < width, grouping.separates(before: remaining) {
                    for unit in grouping.separator.utf8 { put(&output, unit) }
                }
                put(&output, remaining > integer ? 48 : digit(at: point &- remaining, in: digits))
                remaining -= 1
            }
            if fraction > 0 {
                put(&output, 46)
                for index in 0..<fraction { put(&output, digit(at: point &+ index, in: digits)) }
            }
            if scale == .percent { put(&output, 37) }
        }
    }
#endif
