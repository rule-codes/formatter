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

        func precedes(_ index: Int, of count: Int) -> Bool {
            guard index > 0 else { return false }
            let distance = count - index
            let primary = Int(clamping: primary)
            guard distance >= primary else { return false }
            return (distance - primary) % Int(clamping: secondary) == 0
        }

        func separators(in count: Int) -> Int {
            let primary = Int(clamping: primary)
            guard count > primary else { return 0 }
            return 1 + (count - primary - 1) / Int(clamping: secondary)
        }
    }
#endif
