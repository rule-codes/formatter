#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Formatter
    import Testing

    extension Allocations {
        @Test
        func `Formatter.Number.format(_:) of 1.5 makes no allocation`() {
            Self.record("Formatter.Number.format(_: Double)", expected: 0) {
                Benchmark.consume(Formatter.Number().format(1.5))
            }
        }

        @Test
        func `Formatter.Number.format(_:) of pi makes one allocation`() {
            Self.record("Formatter.Number.format(_: Double)", expected: 1) {
                Benchmark.consume(Formatter.Number().format(Double.pi))
            }
        }

        @Test
        func `Formatter.Number.format(_:into:) of 150 makes no allocation`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("Formatter.Number.format(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Formatter.Number().format(150, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Formatter.Number.format(_:into:) of 0.4 makes no allocation`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("Formatter.Number.format(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Formatter.Number().format(0.4, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
    }
#endif
