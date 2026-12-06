#if Cursor
    import Difference

    @usableFromInline
    @inline(__always)
    internal func _binaryWrappingOffset(_ offset: Difference) -> Int {
        let magnitude = Int(bitPattern: offset.magnitude.value)
        return offset.polarity == .negative ? Int.zero &- magnitude : magnitude
    }
#endif
