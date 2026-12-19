#if Number
    protocol Digits {
        var count: Int { get }
        var lastDigit: UInt8 { get }
        subscript(_ index: Int) -> UInt8 { get set }
        mutating func insertZeros(_ count: Int)
        mutating func appendZeros(_ count: Int)
        mutating func insertOne()
        mutating func truncate(to count: Int)
        mutating func discardLast()
    }

    extension Array: Digits where Element == UInt8 {
        var lastDigit: UInt8 { self[count &- 1] }
        mutating func insertZeros(_ count: Int) {
            insert(contentsOf: repeatElement(0, count: count), at: 0)
        }
        mutating func appendZeros(_ count: Int) {
            append(contentsOf: repeatElement(0, count: count))
        }
        mutating func insertOne() { insert(1, at: 0) }
        mutating func discardLast() { removeLast() }
        mutating func truncate(to count: Int) { removeSubrange(count...) }
    }
#endif
