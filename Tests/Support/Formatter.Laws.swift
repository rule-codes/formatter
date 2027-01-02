public import Formatter

extension Formatter::Formatter {
    public enum Laws {}
}

extension Formatter::Formatter.Laws {
    @inlinable
    public static func repeats<F: Formatter::Formatter.`Protocol`>(_ formatter: F, _ value: F.Input) -> Bool
    where F.Output: Equatable, F.Failure: Equatable {
        let first = Result { () throws(F.Failure) in try formatter.format(value) }
        let second = Result { () throws(F.Failure) in try formatter.format(value) }
        return first == second
    }

    @inlinable
    public static func canonical<V: Formattable>(_ value: V) -> Bool
    where V.Formatter.Input == V, V.Formatter.Output: Equatable, V.Formatter.Failure: Equatable {
        let first = Result { () throws(V.Formatter.Failure) in try value.formatted() }
        let second = Result { () throws(V.Formatter.Failure) in try V.formatter.format(value) }
        return first == second
    }
}
