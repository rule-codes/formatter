extension Formatter {

    @usableFromInline
    @safe struct Text {

        @usableFromInline
        let buffer: UnsafeMutableBufferPointer<UInt8>

        @usableFromInline
        var count = 0

        @usableFromInline
        var isCut = false

        @inlinable
        init(_ buffer: UnsafeMutableBufferPointer<UInt8>) {
            unsafe self.buffer = buffer
        }
    }
}

extension Formatter.Text {

    @inlinable
    @inline(__always)
    mutating func append(_ unit: UInt8) {
        if unsafe count < buffer.count {
            unsafe buffer[count] = unit
            count += 1
        } else {
            isCut = true
        }
    }

    @inlinable
    @inline(__always)
    static func written(capacity: Int, isReversed: Bool = false, by write: (inout Self) -> Void) -> String {
        var capacity = max(0, capacity)
        while true {
            var isCut = false
            let string = String(unsafeUninitializedCapacity: capacity) { buffer in
                var text = unsafe Self(buffer)
                write(&text)
                if isReversed {
                    var units = unsafe UnsafeMutableBufferPointer(rebasing: buffer.prefix(text.count))
                    unsafe units.reverse()
                }
                isCut = text.isCut
                return text.count
            }
            if !isCut { return string }
            capacity = size(capacity, of: 2, and: 16)
        }
    }

    @inlinable
    @inline(__always)
    static func size(_ count: Int, of each: Int, and rest: Int) -> Int {
        let product = count.multipliedReportingOverflow(by: each)
        let sum = product.partialValue.addingReportingOverflow(rest)
        return product.overflow || sum.overflow ? .max : sum.partialValue
    }
}
