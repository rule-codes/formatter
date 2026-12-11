#if Number
    public import Cardinal

    extension Formatter.Number {

        public struct Grouping: Sendable, Hashable {

            public let separator: String

            public let primary: Cardinal

            public let secondary: Cardinal

            public init(separator: String, primary: Cardinal, secondary: Cardinal) {
                precondition(primary > 0 && secondary > 0, "group sizes must be positive")
                self.separator = separator
                self.primary = primary
                self.secondary = secondary
            }
        }
    }

    extension Formatter.Number.Grouping {

        public init(separator: String, size: Cardinal) {
            self.init(separator: separator, primary: size, secondary: size)
        }

        func apply(to digits: String) -> String {
            var groups: [Substring] = []
            var end = digits.endIndex
            var size = Int(clamping: primary)
            while digits.distance(from: digits.startIndex, to: end) > size {
                let start = digits.index(end, offsetBy: -size)
                groups.append(digits[start..<end])
                end = start
                size = Int(clamping: secondary)
            }
            groups.append(digits[digits.startIndex..<end])
            return groups.reversed().joined(separator: separator)
        }
    }
#endif
