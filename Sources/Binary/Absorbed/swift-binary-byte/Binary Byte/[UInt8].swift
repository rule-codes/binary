#if Byte
    internal import Byte

    extension [UInt8] {

        /// Appends the bytes of `value` in the given byte order.
        ///
        /// The byte order has no default here: a bare literal is an `Int`,
        /// so `bytes.append(0)` would write eight bytes with one.
        @inlinable
        public mutating func append(_ value: some FixedWidthInteger, endianness: Binary.Endianness) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }

        /// Appends the bytes of a sized integer, little-endian unless said otherwise.
        @inlinable
        public mutating func append(_ value: UInt16, endianness: Binary.Endianness = .little) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }

        /// Appends the bytes of a sized integer, little-endian unless said otherwise.
        @inlinable
        public mutating func append(_ value: Int16, endianness: Binary.Endianness = .little) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }

        /// Appends the bytes of a sized integer, little-endian unless said otherwise.
        @inlinable
        public mutating func append(_ value: UInt32, endianness: Binary.Endianness = .little) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }

        /// Appends the bytes of a sized integer, little-endian unless said otherwise.
        @inlinable
        public mutating func append(_ value: Int32, endianness: Binary.Endianness = .little) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }

        /// Appends the bytes of a sized integer, little-endian unless said otherwise.
        @inlinable
        public mutating func append(_ value: UInt64, endianness: Binary.Endianness = .little) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }

        /// Appends the bytes of a sized integer, little-endian unless said otherwise.
        @inlinable
        public mutating func append(_ value: Int64, endianness: Binary.Endianness = .little) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }
    }
#endif
