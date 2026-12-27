#if Byte
    extension Byte.Size.Scale {

        public enum Base: Sendable, Hashable {

            case decimal

            case binary
        }
    }

    extension Byte.Size.Scale.Base {

        @inlinable
        public var factor: Int {
            switch self {
            case .decimal: 1000
            case .binary: 1024
            }
        }
    }
#endif
