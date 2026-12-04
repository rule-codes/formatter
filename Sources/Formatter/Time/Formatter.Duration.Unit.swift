#if Time
    extension Formatter.Duration {
        public enum Unit: Sendable, Equatable {
            case auto, nanoseconds, microseconds, milliseconds, seconds
        }
    }

    extension Formatter.Duration.Unit {
        public var symbol: String {
            switch self {
            case .auto: ""
            case .nanoseconds: "ns"
            case .microseconds: "µs"
            case .milliseconds: "ms"
            case .seconds: "s"
            }
        }
    }
#endif
