#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Formatter
    import Testing

    extension Allocations {
        @Test
        func `Format.init(_:) of a closure that captures nothing makes no allocation`() {
            Self.record("Formatter.Closure.init(_: (Input) throws(Failure) -> Output)", expected: 0) {
                Benchmark.consume(Formatter.Closure<Int, Int, Never> { $0 })
            }
        }

        @Test
        func `Format.init(_:) of a formatter boxes it in the closure it keeps`() {
            let number = Formatter.Number(fractionDigits: 2)
            Self.record("Formatter.Closure.init(_: F)", expected: 1) {
                Benchmark.consume(Formatter.Closure(number))
            }
        }
    }
#endif
