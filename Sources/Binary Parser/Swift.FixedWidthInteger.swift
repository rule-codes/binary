#if Parser
    public import Binary
    public import Byte

    extension Swift::FixedWidthInteger {

        @inlinable
        internal init?(consuming input: inout ArraySlice<Byte>, endianness: Binary.Endianness) {
            guard let value = Self(consuming: &input, width: MemoryLayout<Self>.size) else { return nil }
            self = endianness == .little ? value.byteSwapped : value
        }

        @inlinable
        @inline(__always)
        internal init?(consuming input: inout ArraySlice<Byte>, width: Int) {
            guard input.count >= width else { return nil }
            var value: Self = 0
            var read = 0
            while read < width, let byte = input.popFirst() {
                value = value << 8 | Self(truncatingIfNeeded: byte.bitPattern)
                read += 1
            }
            self = value
        }

        @inlinable
        internal init?<Source: RangeReplaceableCollection>(
            consuming source: inout Source,
            endianness: Binary.Endianness
        ) where Source.Element == Byte {
            let size = MemoryLayout<Self>.size
            guard let value = Self(bytes: source.prefix(size), endianness: endianness) else { return nil }
            source.removeFirst(size)
            self = value
        }
    }
#endif
