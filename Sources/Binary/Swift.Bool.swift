public import Byte

extension Swift::Bool {

    @inlinable
    public func bytes<Sink: RangeReplaceableCollection>(into sink: inout Sink) where Sink.Element == Byte {
        sink.append(Byte(bitPattern: self ? 1 : 0))
    }

    @inlinable
    public func bytes() -> [Byte] {
        var output: [Byte] = []
        bytes(into: &output)
        return output
    }

    @inlinable
    public init?(bytes: some Swift::Collection<Byte>) {
        guard bytes.count == 1, let byte = bytes.first else { return nil }
        switch byte.bitPattern {
        case 0: self = false
        case 1: self = true
        default: return nil
        }
    }
}
