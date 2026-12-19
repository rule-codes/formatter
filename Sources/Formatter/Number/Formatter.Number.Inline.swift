#if Number
    extension Formatter.Number {
        struct Inline {
            var storage: InlineArray<768, UInt8>
            private(set) var count: Int

            init() {
                storage = InlineArray(repeating: 0)
                count = 0
            }
        }
    }

    extension Formatter.Number.Inline: Digits {
        mutating func append(_ digit: UInt8) {
            storage[count] = digit
            count += 1
        }

        subscript(_ index: Int) -> UInt8 {
            get { storage[index] }
            set { storage[index] = newValue }
        }

        var lastDigit: UInt8 { storage[count &- 1] }

        mutating func insertZeros(_ shift: Int) {
            var index = count
            while index > 0 {
                index -= 1
                storage[index + shift] = storage[index]
            }
            for index in 0..<shift { storage[index] = 0 }
            count += shift
        }

        mutating func appendZeros(_ extra: Int) {
            for index in count..<(count + extra) { storage[index] = 0 }
            count += extra
        }

        mutating func insertOne() {
            insertZeros(1)
            storage[0] = 1
        }

        mutating func truncate(to length: Int) { count = length }

        mutating func discardLast() { count -= 1 }
    }
#endif
