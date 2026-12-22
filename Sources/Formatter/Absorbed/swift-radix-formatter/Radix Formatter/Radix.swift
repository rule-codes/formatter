#if Radix
    public import Radix

    extension Radix {

        @usableFromInline
        var widestDigit: Int {
            var widest = 1
            for digit in digits {
                widest = max(widest, digit.utf8.count)
            }
            return widest
        }
    }
#endif
