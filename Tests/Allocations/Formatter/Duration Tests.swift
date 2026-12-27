#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Formatter
    import Testing

    extension Allocations {
        @Test
        func `Formatter.Duration.scaled(for:) makes no allocation`() {
            let formatter = Formatter.Duration(numeric: Formatter.Number())
            Self.record("Formatter.Duration.scaled(for:)", expected: 0) {
                Benchmark.consume(formatter.scaled(for: .milliseconds(1_500)))
            }
        }

        @Test
        func `Formatter.Duration.format(_:) of a short duration makes no allocation`() {
            let formatter = Formatter.Duration(numeric: Formatter.Number())
            Self.record("Formatter.Duration.format(_:)", expected: 0) {
                Benchmark.consume(formatter.format(.milliseconds(1_500)))
            }
        }
    }
#endif
