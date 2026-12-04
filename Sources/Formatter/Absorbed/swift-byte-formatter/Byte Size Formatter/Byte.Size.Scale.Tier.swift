#if Byte
    extension Byte.Size.Scale {

        public struct Tier {

            public let exponent: Int

            public let symbol: String

            @inlinable
            public init(exponent: some BinaryInteger, symbol: String) {
                guard let exponent = Int(exactly: exponent) else {
                    preconditionFailure("byte-size tier exponent must fit in Int")
                }
                self.exponent = exponent
                self.symbol = symbol
            }
        }
    }

    extension Byte.Size.Scale.Tier: Sendable {}
    extension Byte.Size.Scale.Tier: Equatable {}
    extension Byte.Size.Scale.Tier: Hashable {}
#endif
