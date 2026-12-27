#if Cursor
    public import Byte
    public import Ordinal

    extension Swift::Span where Element == Byte {

        @inlinable
        @_lifetime(copy self)
        internal func _bytes(from start: Ordinal, to end: Ordinal) -> Self? {
            let lower = Int(bitPattern: start)
            let upper = Int(bitPattern: end)
            guard lower >= 0, lower <= upper, upper <= count else { return nil }
            return extracting(lower..<upper)
        }
    }
#endif
