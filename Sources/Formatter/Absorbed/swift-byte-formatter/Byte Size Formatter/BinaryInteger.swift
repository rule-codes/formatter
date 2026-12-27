#if Byte
    extension BinaryInteger {

        @inlinable
        public func formatted(_ format: Byte.Size.Formatter<Self>) -> String {
            format.format(self)
        }

    }
#endif

#if Conversions
    extension BinaryInteger {

        @inlinable
        @_disfavoredOverload
        public func formatted<F>(_ format: F) throws(Formatter.Error) -> F.Output
        where F: Formatter.`Protocol`, F.Input: Swift::BinaryInteger, F.Failure == Never {
            guard let value = F.Input(exactly: self) else { throw .unrepresentable }
            return format.format(value)
        }
    }
#endif
