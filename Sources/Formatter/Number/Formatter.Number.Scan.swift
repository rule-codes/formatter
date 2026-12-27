#if Number
    extension Formatter.Number {
        struct Scan {
            private(set) var digits = InlineArray<32, UInt8>(repeating: 48)
            private(set) var count = 0
            private var integerCount = 0
            private var magnitude = 0
            private var exponentNegative = false
            private var seenPoint = false
            private var inExponent = false
        }
    }

    extension Formatter.Number.Scan {
        init(_ value: Double) {
            self.init()
            value.magnitude.write(to: &self)
        }

        var point: Int { integerCount &+ (exponentNegative ? 0 &- magnitude : magnitude) }

        private mutating func consume(_ byte: UInt8) {
            if inExponent {
                if byte == 45 {
                    exponentNegative = true
                } else if byte != 43 {
                    magnitude = magnitude &* 10 &+ Int(byte & 15)
                }
            } else if byte == 101 {
                inExponent = true
            } else if byte == 46 {
                seenPoint = true
            } else {
                if !seenPoint { integerCount += 1 }
                digits[count & 31] = byte
                count += 1
            }
        }
    }

    extension Formatter.Number.Scan: TextOutputStream {
        mutating func write(_ string: String) {
            for byte in string.utf8 { consume(byte) }
        }

        mutating func _writeASCII(_ buffer: UnsafeBufferPointer<UInt8>) {
            for unsafe byte in unsafe buffer { consume(byte) }
        }
    }
#endif
