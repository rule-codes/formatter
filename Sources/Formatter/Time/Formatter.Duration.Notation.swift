#if Time
    extension Formatter.Duration {
        public enum Notation: Sendable, Equatable {
            case spaced, compactName
        }
    }

    extension Formatter.Duration.Notation {
        public var separator: String {
            switch self {
            case .spaced: " "
            case .compactName: ""
            }
        }
    }
#endif
