#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Formatter
    import Testing

    extension Allocations {
        @Test
        func `Format.init(_:) of a closure that captures nothing makes no allocation`() {
            Self.record("Format.init(_:)", expected: 0) {
                Benchmark.consume(Format<Int, Int, Never> { $0 })
            }
        }

        @Test
        func `Format.init(_:) of a formatter boxes it in the closure it keeps`() {
            let number = Formatter.Number(fractionDigits: 2)
            Self.record("Format.init(_:)", expected: 1) {
                Benchmark.consume(Format(number))
            }
        }
    }
#endif
