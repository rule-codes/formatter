import Formatter
import Formatter_Test_Support
import Testing

private struct Count: Formattable {
    let value: Int
}

extension Count {
    static var formatter: Digits { Digits() }
}

private struct Digits: Formatter::Formatter.`Protocol` {
    enum Failure: Swift::Error, Equatable {
        case negative
    }

    func format(_ count: Count) throws(Failure) -> String {
        guard count.value >= 0 else { throw .negative }
        return "\(count.value)"
    }
}

@Suite struct `Formatter.Laws Tests` {
    @Test(arguments: [7, -1])
    func `a value is written or refused the same way each time`(value: Int) {
        #expect(Formatter::Formatter.Laws.repeats(Digits(), Count(value: value)))
        #expect(Formatter::Formatter.Laws.canonical(Count(value: value)))
    }
}
