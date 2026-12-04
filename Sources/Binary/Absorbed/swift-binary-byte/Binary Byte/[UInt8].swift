#if Byte
    internal import Byte

    extension [UInt8] {

        /// Appends the bytes of `value` in the given byte order.
        @inlinable
        public mutating func append<Value: FixedWidthInteger>(
            _ value: Value,
            endianness: Binary.Endianness = .little
        ) {
            append(contentsOf: [Byte](value, endianness: endianness).map({ $0.bitPattern }))
        }
    }
#endif
