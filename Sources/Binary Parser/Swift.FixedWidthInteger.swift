#if Parser
    public import Binary
    public import Byte

    extension Swift::FixedWidthInteger {

        @inlinable
        internal init?(consuming input: inout ArraySlice<Byte>, endianness: Binary.Endianness) {
            let size = MemoryLayout<Self>.size
            guard let value = Self(bytes: input.prefix(size), endianness: endianness) else { return nil }
            input = input.dropFirst(size)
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
