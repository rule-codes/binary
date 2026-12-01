public import Byte

extension Swift::Double {

    @inlinable
    public func bytes<Sink: RangeReplaceableCollection>(
        into sink: inout Sink,
        endianness: Binary.Endianness = .little
    ) where Sink.Element == Byte {
        bitPattern.bytes(into: &sink, endianness: endianness)
    }

    /// Disfavored, so that where the result's type is open, a `[UInt8]` form declared elsewhere for floating-point
    /// values (IEEE 754's) is not ambiguous with this one.
    @_disfavoredOverload
    @inlinable
    public func bytes(endianness: Binary.Endianness = .little) -> [Byte] {
        var output: [Byte] = []
        output.reserveCapacity(MemoryLayout<UInt64>.size)
        bytes(into: &output, endianness: endianness)
        return output
    }

    @inlinable
    public init?(
        bytes: some Swift::Collection<Byte>,
        endianness: Binary.Endianness = .little
    ) {
        guard let pattern = UInt64(bytes: bytes, endianness: endianness) else { return nil }
        self.init(bitPattern: pattern)
    }
}
