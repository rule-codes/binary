public import Byte
public import Tagged

extension Tagged where Underlying == Swift::Double {

    @inlinable
    public func bytes<Sink: RangeReplaceableCollection>(
        into sink: inout Sink,
        endianness: Binary.Endianness = .little
    ) where Sink.Element == Byte {
        underlying.bytes(into: &sink, endianness: endianness)
    }

    @inlinable
    public func bytes(endianness: Binary.Endianness = .little) -> [Byte] {
        underlying.bytes(endianness: endianness)
    }

    @inlinable
    public init?(
        bytes: some Swift::Collection<Byte>,
        endianness: Binary.Endianness = .little
    ) {
        guard let value = Swift::Double(bytes: bytes, endianness: endianness) else { return nil }
        self.init(_unchecked: value)
    }
}
