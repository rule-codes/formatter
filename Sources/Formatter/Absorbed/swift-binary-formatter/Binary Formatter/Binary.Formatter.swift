#if Binary
    public import Binary

    extension Binary {

        public struct Formatter<Bytes: Swift::Collection>: Sendable, Formatter::Formatter
                .`Protocol`
        where Bytes.Element == Byte {

            @usableFromInline
            let byte: Byte.Formatter

            @usableFromInline
            let separator: String

            @inlinable
            public init(byte: Byte.Formatter = .hexadecimal, separator: String = "") {
                self.byte = byte
                self.separator = separator
            }
        }
    }

    extension Binary.Formatter {

        public typealias Input = Bytes

        public typealias Output = String

        public typealias Failure = Never

        @inlinable
        public func format(_ value: Bytes) -> String {
            var output = ""
            let each = byte.width &+ separator.utf8.count
            output.reserveCapacity(Formatter::Formatter.Text.size(value.count, of: each, and: 0))
            var first = true
            for element in value {
                if !first {
                    output += separator
                }
                output += byte.format(element)
                first = false
            }
            return output
        }
    }

    extension Binary.Formatter {

        @inlinable
        public static var hex: Self {
            Self(byte: .hexadecimal, separator: "")
        }

        @inlinable
        public static var spaced: Self {
            Self(byte: .hexadecimal, separator: " ")
        }
    }

    extension Binary.Formatter: Swift.Equatable where Bytes: Swift.Equatable {}
    extension Binary.Formatter: Swift.Hashable where Bytes: Swift.Hashable {}
#endif
