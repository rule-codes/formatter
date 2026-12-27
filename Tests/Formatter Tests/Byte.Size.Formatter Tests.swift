#if Byte
    import Testing

    @testable import Formatter

    private let decimal = Byte.Size.Scale(
        base: .decimal,
        unitSymbol: "B",
        tiers: [
            .init(exponent: 1, symbol: "k"),
            .init(exponent: 2, symbol: "M"),
            .init(exponent: 3, symbol: "G"),
        ]
    )

    private let iec = Byte.Size.Scale(
        base: .binary,
        unitSymbol: "B",
        tiers: [
            .init(exponent: 1, symbol: "Ki"),
            .init(exponent: 2, symbol: "Mi"),
            .init(exponent: 3, symbol: "Gi"),
        ]
    )

    enum `Byte.Size.Formatter Tests` {}

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - Decimal` {

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `Renders kilobytes with one fractional digit`() {
                #expect(1500.formatted(Byte.Size.Formatter(scale: decimal)) == "1.5 kB")
            }

            @Test
            func `Renders megabytes`() {
                #expect(1_500_000.formatted(Byte.Size.Formatter(scale: decimal)) == "1.5 MB")
            }

            @Test
            func `Renders gigabytes`() {
                #expect(2_000_000_000.formatted(Byte.Size.Formatter(scale: decimal)) == "2.0 GB")
            }

            @Test
            func `Values below the first tier render in the base unit`() {
                #expect(500.formatted(Byte.Size.Formatter(scale: decimal)) == "500.0 B")
            }

            @Test
            func `Exactly one base renders 1.0 of the first tier`() {
                #expect(1000.formatted(Byte.Size.Formatter(scale: decimal)) == "1.0 kB")
            }
        }
    }

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - IEC` {

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `Renders kibibytes`() {
                #expect(1536.formatted(Byte.Size.Formatter(scale: iec)) == "1.5 KiB")
            }

            @Test
            func `Renders mebibytes`() {
                #expect((3 * 1024 * 1024).formatted(Byte.Size.Formatter(scale: iec)) == "3.0 MiB")
            }

            @Test
            func `Exactly one kibibyte`() {
                #expect(1024.formatted(Byte.Size.Formatter(scale: iec)) == "1.0 KiB")
            }

            @Test
            func `Zero renders in the base unit`() {
                #expect(0.formatted(Byte.Size.Formatter(scale: iec)) == "0.0 B")
            }
        }
    }

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - Precision` {

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `Precision zero drops the fraction`() {
                #expect(1536.formatted(Byte.Size.Formatter(scale: iec, precision: 0)) == "1 KiB")
            }

            @Test
            func `Precision two pads fractional digits`() {
                #expect(1536.formatted(Byte.Size.Formatter(scale: iec, precision: 2)) == "1.50 KiB")
            }

            @Test
            func `Fractional digits truncate toward zero`() {

                #expect(1900.formatted(Byte.Size.Formatter(scale: iec, precision: 1)) == "1.8 KiB")
            }
        }
    }

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - Separator` {

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `Empty separator joins mantissa and unit`() {
                #expect(1536.formatted(Byte.Size.Formatter(scale: iec, separator: "")) == "1.5KiB")
            }
        }
    }

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - Sign and types` {

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `Negative counts render with a leading minus`() {
                #expect((-1536).formatted(Byte.Size.Formatter(scale: iec)) == "-1.5 KiB")
            }

            @Test
            func `Works for an unsigned count type`() {
                let count: UInt = 1536
                #expect(count.formatted(Byte.Size.Formatter(scale: iec)) == "1.5 KiB")
            }

            @Test
            func `Values above the top tier stay on the top tier`() {

                let kOnly = Byte.Size.Scale(
                    base: .decimal,
                    unitSymbol: "B",
                    tiers: [.init(exponent: 1, symbol: "k")]
                )
                #expect(5_000_000.formatted(Byte.Size.Formatter(scale: kOnly)) == "5000.0 kB")
            }
        }
    }

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - Formatter.Protocol conformance` {

            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `format() method renders directly`() {
                let format = Byte.Size.Formatter<Int>(scale: iec)
                #expect(format.format(1536) == "1.5 KiB")
            }

            @Test
            func `Works via the generic formatted overload`() {
                #expect(1536.formatted(Byte.Size.Formatter<Int>(scale: iec)) == "1.5 KiB")
            }
        }
    }

    extension `Byte.Size.Formatter Tests` {
        @Suite
        struct `Byte.Size.Formatter - Extremes` {

            @Test
            func `A count type too small for the base stays in the base unit`() {
                #expect(Int8.min.formatted(Byte.Size.Formatter(scale: decimal)) == "-128.0 B")
                #expect(UInt8.max.formatted(Byte.Size.Formatter(scale: iec)) == "255.0 B")
            }

            @Test
            func `The largest counts keep every fraction digit exact`() {
                #expect(UInt32.max.formatted(Byte.Size.Formatter(scale: decimal, precision: 9)) == "4.294967295 GB")
                #expect(UInt16.max.formatted(Byte.Size.Formatter(scale: decimal, precision: 4)) == "65.5350 kB")
                #expect(Int64.min.formatted(Byte.Size.Formatter(scale: decimal, precision: 9)) == "-9223372036.854775808 GB")
            }

            @Test(arguments: [0, 1, 999, 1_000, 1_001, 123_456_789, 4_294_967_294, 4_294_967_295] as [UInt32])
            func `The digits are those of a division in a wider type`(count: UInt32) {
                var rest = count % 1_000_000_000
                var wide = UInt64(rest)
                for _ in 0..<12 {
                    wide *= 10
                    #expect(Byte.Size.Formatter<UInt32>.nextDigit(of: &rest, over: 1_000_000_000) == Int(wide / 1_000_000_000))
                    wide %= 1_000_000_000
                    #expect(UInt64(rest) == wide)
                }
            }

            @Test
            func `A tier beyond every count is never chosen`() {
                let scale = Byte.Size.Scale(
                    base: .decimal,
                    unitSymbol: "B",
                    tiers: [.init(exponent: 1, symbol: "k"), .init(exponent: .max, symbol: "?")]
                )
                #expect(UInt64.max.formatted(Byte.Size.Formatter(scale: scale, precision: 0)) == "18446744073709551 kB")
            }

            @Test
            func `A tier of the unit itself names every count but zero`() {
                let scale = Byte.Size.Scale(base: .binary, unitSymbol: "B", tiers: [.init(exponent: 0, symbol: "one ")])
                #expect(1.formatted(Byte.Size.Formatter(scale: scale, precision: 0)) == "1 one B")
                #expect(0.formatted(Byte.Size.Formatter(scale: scale, precision: 0)) == "0 B")
            }
        }
    }
#endif
