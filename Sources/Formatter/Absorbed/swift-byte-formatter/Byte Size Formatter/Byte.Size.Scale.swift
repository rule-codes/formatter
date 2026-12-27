#if Byte
    extension Byte.Size {

        public struct Scale {

            public let base: Base

            public let unitSymbol: String

            public let tiers: [Tier]

            @inlinable
            public init(base: Base, unitSymbol: String, tiers: [Tier]) {
                self.base = base
                self.unitSymbol = unitSymbol
                self.tiers = tiers
            }
        }
    }

    extension Byte.Size.Scale: Sendable {}
    extension Byte.Size.Scale: Equatable {}
    extension Byte.Size.Scale: Hashable {}
#endif
