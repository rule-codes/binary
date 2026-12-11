public import Byte

extension Swift::Double {

    @inlinable
    public func bytes<Sink: RangeReplaceableCollection>(
        into sink: inout Sink,
        endianness: Binary.Endianness = .little
    ) where Sink.Element == Byte {
        bitPattern.bytes(into: &sink, endianness: endianness)
    }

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
