#if Number
    public import Cardinal

    extension Formatter.Number {

        public struct Grouping: Sendable, Hashable {

            public let separator: String

            public let primary: Cardinal

            public let secondary: Cardinal

            public init(separator: String, primary: Cardinal, secondary: Cardinal) throws(Formatter.Error) {
                guard primary > 0, secondary > 0 else { throw .emptyGroup }
                self.separator = separator
                self.primary = primary
                self.secondary = secondary
            }
        }
    }

    extension Formatter.Number.Grouping {

        public init(separator: String, size: Cardinal) throws(Formatter.Error) {
            try self.init(separator: separator, primary: size, secondary: size)
        }

        func separates(before remaining: Int) -> Bool {
            let primary = Int(clamping: primary)
            guard remaining >= primary else { return false }
            return (remaining &- primary).isMultiple(of: Int(clamping: secondary))
        }

        func separators(in width: Int) -> Int {
            let primary = Int(clamping: primary)
            guard width > primary else { return 0 }
            return (width &- primary &- 1) / max(1, Int(clamping: secondary)) &+ 1
        }
    }
#endif
