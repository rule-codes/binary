#if Byte
    internal import Byte

    extension [UInt8] {

        @usableFromInline
        internal mutating func appendBytes(
            of value: some FixedWidthInteger,
            endianness: Binary.Endianness
        ) {
            let size = MemoryLayout.size(ofValue: value)
            for position in (0..<size) {
                let index = endianness == .little ? position : size - 1 - position
                append(UInt8(truncatingIfNeeded: value >> (index &* 8)))
            }
        }

        @inlinable
        public mutating func append(_ value: some FixedWidthInteger, endianness: Binary.Endianness) {
            appendBytes(of: value, endianness: endianness)
        }

        @inlinable
        public mutating func append(_ value: UInt16, endianness: Binary.Endianness = .little) {
            appendBytes(of: value, endianness: endianness)
        }

        @inlinable
        public mutating func append(_ value: Int16, endianness: Binary.Endianness = .little) {
            appendBytes(of: value, endianness: endianness)
        }

        @inlinable
        public mutating func append(_ value: UInt32, endianness: Binary.Endianness = .little) {
            appendBytes(of: value, endianness: endianness)
        }

        @inlinable
        public mutating func append(_ value: Int32, endianness: Binary.Endianness = .little) {
            appendBytes(of: value, endianness: endianness)
        }

        @inlinable
        public mutating func append(_ value: UInt64, endianness: Binary.Endianness = .little) {
            appendBytes(of: value, endianness: endianness)
        }

        @inlinable
        public mutating func append(_ value: Int64, endianness: Binary.Endianness = .little) {
            appendBytes(of: value, endianness: endianness)
        }
    }
#endif
