public import Byte

extension Swift::FixedWidthInteger {

    @inlinable
    public static func bytes(_ value: Self, endianness: Binary.Endianness = .little) -> [Byte] {
        var output: [Byte] = []
        output.reserveCapacity(MemoryLayout<Self>.size)
        value.bytes(into: &output, endianness: endianness)
        return output
    }

    @inlinable
    public func bytes(endianness: Binary.Endianness = .little) -> [Byte] {
        Self.bytes(self, endianness: endianness)
    }

    @inlinable
    public init?(
        bytes: some Swift::Collection<Byte>,
        endianness: Binary.Endianness = .little
    ) {
        let size = MemoryLayout<Self>.size
        guard bytes.count == size else { return nil }
        var result: Self = 0
        var position = 0
        for byte in bytes {
            let index = endianness == .little ? position : size - 1 &- position
            result |=
                Self(truncatingIfNeeded: byte.bitPattern)
                &<< Self(truncatingIfNeeded: index &* 8)
            position &+= 1
        }
        self = result
    }

    @inlinable
    public init?(
        _ bytes: borrowing Swift::Span<Byte>,
        endianness: Binary.Endianness = .little
    ) {
        let size = MemoryLayout<Self>.size
        guard bytes.count == size else { return nil }
        self.init(_assembling: bytes, endianness: endianness)
    }

    @inlinable
    internal init(
        _assembling bytes: borrowing Swift::Span<Byte>,
        endianness: Binary.Endianness
    ) {
        let count = bytes.count
        var result: Self = 0
        for position in 0..<count {
            let index = endianness == .little ? position : count - 1 - position
            result |=
                Self(truncatingIfNeeded: bytes[position].bitPattern)
                &<< Self(truncatingIfNeeded: index &* 8)
        }
        self = result
    }

    @inlinable
    public func bytes<Sink: RangeReplaceableCollection>(
        into sink: inout Sink,
        endianness: Binary.Endianness = .little
    ) where Sink.Element == Byte {
        let size = MemoryLayout<Self>.size
        for position in (0..<size) {
            let index = endianness == .little ? position : size - 1 - position
            sink.append(
                Byte(
                    bitPattern: UInt8(
                        truncatingIfNeeded: self &>> Self(truncatingIfNeeded: index &* 8)
                    )
                )
            )
        }
    }

    @inlinable
    public func bytes<Output: RangeReplaceableCollection>(
        endianness: Binary.Endianness = .little
    ) -> Output where Output.Element == Byte {
        var output = Output()
        output.reserveCapacity(MemoryLayout<Self>.size)
        bytes(into: &output, endianness: endianness)
        return output
    }

}

#if Byte
    extension Swift::FixedWidthInteger {

        @_disfavoredOverload
        @inlinable
        public static func bytes(_ value: Self, endianness: Binary.Endianness = .little) -> [UInt8] {
            let typed: [Byte] = Self.bytes(value, endianness: endianness)
            return typed.map({ $0.bitPattern })
        }

        @_disfavoredOverload
        @inlinable
        public func bytes(endianness: Binary.Endianness = .little) -> [UInt8] {
            Self.bytes(self, endianness: endianness)
        }

        @_disfavoredOverload
        @inlinable
        public init?(bytes: [UInt8], endianness: Binary.Endianness = .little) {
            self.init(bytes: bytes.map(Byte.init(bitPattern:)), endianness: endianness)
        }
    }

#endif
