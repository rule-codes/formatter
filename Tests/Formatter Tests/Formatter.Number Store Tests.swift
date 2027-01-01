#if Number
    import Standard_Library_Extensions_Test_Support
    import Testing

    @testable import Formatter

    enum `Formatter.Number Store Tests` {}

    extension `Formatter.Number Store Tests` {
        @Suite(.hang)
        struct `The digits behind number formatting` {
            static func digits(of scan: Formatter.Number.Scan) -> [UInt8] { (0..<scan.count).map { scan.digits[$0] } }

            @Test
            func `Text written to a scan gives its digits and the place of the decimal point`() {
                var scan = Formatter.Number.Scan()
                scan.write("12.5e+3")
                #expect(scan.point == 5)
                #expect(Self.digits(of: scan) == Array("125".utf8))
                var small = Formatter.Number.Scan()
                small.write("1.5e-3")
                #expect(small.point == -2)
            }

            @Test
            func `The largest, the smallest and the longest doubles fit in a scan`() {
                let largest = Formatter.Number.Scan(.greatestFiniteMagnitude)
                #expect(largest.point == 309)
                #expect(Self.digits(of: largest) == Array("17976931348623157".utf8))
                let smallest = Formatter.Number.Scan(-.leastNonzeroMagnitude)
                #expect(smallest.point == -323)
                #expect(Self.digits(of: smallest) == Array("5".utf8))
                #expect(Formatter.Number.Scan(0.000_123_456_789_012_345_67).count <= 32)
                #expect(Formatter.Number.Scan(9_007_199_254_740_991).count <= 32)
            }

            @Test
            func `The separators counted for a width are those that are written`() throws {
                for (primary, secondary) in [(1, 1), (3, 3), (3, 2), (2, 5)] as [(Cardinal, Cardinal)] {
                    let grouping = try Formatter.Number.Grouping(separator: ",", primary: primary, secondary: secondary)
                    for width in 1...20 {
                        #expect(grouping.separators(in: width) == (1..<width).count { grouping.separates(before: $0) })
                    }
                }
            }
        }
    }
#endif
