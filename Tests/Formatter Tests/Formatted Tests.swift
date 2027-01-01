#if Binary && BitPattern && Byte && Conversions
    import Binary
    import Bit_Pattern
    import Byte
    import Formatter
    import Standard_Library_Extensions_Test_Support
    import Testing

    enum `Formatted Tests` {}

    extension `Formatted Tests` {
        @Suite(.hang)
        struct `A value formats itself with any formatter of its type` {
            @Test
            func `A byte, its collection, a mask and an integer give what the formatter gives`() {
                let byte = Formatter.Closure<Byte, String, Never> { "\($0.underlying)" }
                #expect(Byte(7).formatted(byte) == "7")
                let bytes = Formatter.Closure<[Byte], String, Never> { "\($0.count) bytes" }
                #expect([Byte(1), Byte(2)].formatted(bytes) == "2 bytes")
                let mask = Formatter.Closure<Bit.Pattern<UInt8>.Mask, String, Never> { _ in "a mask" }
                #expect(Bit.Pattern<UInt8>.Mask(3).formatted(mask) == "a mask")
                let number = Formatter.Closure<Int, String, Never> { "#\($0)" }
                #expect(5.formatted(number) == "#5")
            }

            @Test
            func `A closure formatter made from another formatter formats as it does`() {
                let source = Formatter.Closure<Int, String, Never> { "<\($0)>" }
                let copy = Formatter.Closure(source)
                #expect(copy.format(4) == "<4>")
            }
        }
    }
#endif
