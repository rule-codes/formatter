#if Number
    import Byte

    extension Formatter.Number {
        @unsafe struct Sink {
            let base: UnsafeMutablePointer<UInt8>?
            let capacity: Int
            var count: Int

            init() {
                unsafe base = nil
                unsafe capacity = 0
                unsafe count = 0
            }

            init(base: UnsafeMutablePointer<UInt8>, capacity: Int) {
                unsafe self.base = base
                unsafe self.capacity = capacity
                unsafe count = 0
            }
        }
    }

    extension Formatter.Number.Sink: @unsafe RangeReplaceableCollection {
        typealias Element = Byte
        typealias Index = Int

        var startIndex: Int { 0 }
        var endIndex: Int { unsafe count }
        func index(after index: Int) -> Int { index + 1 }

        subscript(position: Int) -> Byte {
            unsafe Byte(bitPattern: base.unsafelyUnwrapped[position])
        }

        mutating func append(_ element: Byte) {
            precondition(unsafe count < capacity, "Sink is full")
            unsafe base.unsafelyUnwrapped[count] = UInt8(bitPattern: element)
            unsafe count += 1
        }

        mutating func replaceSubrange<Replacement: Swift.Collection>(
            _ subrange: Range<Int>,
            with newElements: Replacement
        ) where Replacement.Element == Byte {
            precondition(unsafe subrange.lowerBound == count && subrange.upperBound == count, "Sink only appends")
            for element in newElements { unsafe append(element) }
        }
    }
#endif
