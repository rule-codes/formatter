#if Number
    import Byte
    import Testing

    @testable import Formatter

    enum `Formatter.Number Store Tests` {}

    extension `Formatter.Number Store Tests` {
        @Suite(.timeLimit(.minutes(1)))
        struct `The stores behind number formatting` {
            @Test
            func `Text written to a scan gives its digits and the place of the decimal point`() {
                var scan = Formatter.Number.Scan()
                scan.write("12.5e+3")
                #expect(scan.point == 5)
                #expect([scan.digits[0], scan.digits[1], scan.digits[2]] == [1, 2, 5])
                var small = Formatter.Number.Scan()
                small.write("1.5e-3")
                #expect(small.point == -2)
            }

            @Test
            func `An array of digits changes as the inline store does`() {
                var array: [UInt8] = [4, 2]
                var inline = Formatter.Number.Inline()
                for digit in array { inline.append(digit) }
                func same() -> Bool { (0..<inline.count).map { inline[$0] } == array }
                array.insertZeros(2)
                inline.insertZeros(2)
                #expect(same())
                array.appendZeros(3)
                inline.appendZeros(3)
                #expect(same())
                array.insertOne()
                inline.insertOne()
                #expect(same())
                array.truncate(to: 4)
                inline.truncate(to: 4)
                #expect(same())
                array.discardLast()
                inline.discardLast()
                #expect(same() && array == [1, 0, 0])
            }

            @Test
            func `A sink over a buffer holds what was appended, in order`() {
                #expect(unsafe Formatter.Number.Sink().isEmpty)
                var memory = [UInt8](repeating: 0, count: 4)
                memory.withUnsafeMutableBufferPointer { buffer in
                    var sink = unsafe Formatter.Number.Sink(base: buffer.baseAddress.unsafelyUnwrapped, capacity: buffer.count)
                    unsafe sink.append(Byte(bitPattern: 1))
                    unsafe sink.replaceSubrange(sink.endIndex..<sink.endIndex, with: [Byte(bitPattern: 2), Byte(bitPattern: 3)])
                    let held = unsafe sink.map { UInt8(bitPattern: $0) }
                    #expect(held == [1, 2, 3])
                }
                #expect(memory == [1, 2, 3, 0])
            }
        }
    }
#endif
