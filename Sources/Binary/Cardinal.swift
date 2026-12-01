public import Byte
public import Cardinal

extension Cardinal {

    @inlinable
    public func bytes<Sink: RangeReplaceableCollection>(
        into sink: inout Sink,
        endianness: Binary.Endianness = .little
    ) where Sink.Element == Byte {
        UInt64(rawValue).bytes(into: &sink, endianness: endianness)
    }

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
        guard let value = UInt64(bytes: bytes, endianness: endianness), let whole = UInt(exactly: value) else {
            return nil
        }
        self.init(whole)
    }
}
