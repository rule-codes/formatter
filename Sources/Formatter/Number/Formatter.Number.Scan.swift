#if Number
    extension Formatter.Number {
        struct Scan {
            var digits = Inline()
            private var significant = 0
            private var integerCount = 0
            private var magnitude = 0
            private var exponentNegative = false
            private var seenPoint = false
            private var inExponent = false
        }
    }

    extension Formatter.Number.Scan {
        var point: Int { integerCount + (exponentNegative ? -magnitude : magnitude) }

        private mutating func consume(_ byte: UInt8) {
            if inExponent {
                if byte == 45 {
                    exponentNegative = true
                } else if byte != 43 {
                    magnitude = magnitude * 10 + Int(byte - 48)
                }
            } else if byte == 101 {
                inExponent = true
            } else if byte == 46 {
                seenPoint = true
            } else {
                significant += 1
                if !seenPoint { integerCount += 1 }
                digits.append(byte - 48)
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
