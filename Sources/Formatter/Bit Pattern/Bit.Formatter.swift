#if BitPattern
    public import Bit_Pattern
    public import Cardinal

    extension Bit {

        public struct Formatter<Carrier>: Sendable
        where Carrier: FixedWidthInteger & UnsignedInteger {

            @usableFromInline
            let order: Bit.Order

            @usableFromInline
            let group: Int?

            @usableFromInline
            let separator: String

            @inlinable
            public init(order: Bit.Order = .msb) {
                self.order = order
                self.group = nil
                self.separator = ""
            }

            @inlinable
            public init(
                order: Bit.Order = .msb,
                group: Cardinal,
                separator: String = " "
            ) throws(Formatter::Formatter.Error) {
                guard group > 0 else { throw .emptyGroup }
                self.order = order
                self.group = Int(clamping: group)
                self.separator = separator
            }
        }
    }

    extension Bit.Formatter: Formatter::Formatter.`Protocol` {}

    extension Bit.Formatter {

        public typealias Output = String

        public typealias Failure = Never

        @inlinable
        public func format(_ value: Bit.Pattern<Carrier>.Mask) -> String {
            let width = Carrier.bitWidth
            let bits = value.underlying

            var output = ""
            output.reserveCapacity(width &+ (group.map { width / max(1, $0) } ?? 0))

            for step in 0..<width {
                if let group, step != 0, step.isMultiple(of: group) {
                    output += separator
                }

                let position: Int
                switch order {
                case .msb: position = width - 1 - step
                case .lsb: position = step
                }

                output.append((bits >> position) & 1 == 1 ? "1" : "0")
            }

            return output
        }
    }

    extension Bit.Formatter {

        @inlinable
        public static var base2: Self { Self(order: .msb) }

        @inlinable
        public static func base2(order: Bit.Order) -> Self { Self(order: order) }

        @inlinable
        public func grouped(by size: Cardinal, separator: String = " ") throws(Formatter::Formatter.Error) -> Self {
            try Self(order: order, group: size, separator: separator)
        }
    }

    extension Bit.Formatter: Swift.Equatable where Carrier: Swift.Equatable {}
    extension Bit.Formatter: Swift.Hashable where Carrier: Swift.Hashable {}
#endif
