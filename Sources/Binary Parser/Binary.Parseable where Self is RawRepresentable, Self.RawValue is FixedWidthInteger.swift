#if Parser
    public import Binary
    public import Byte

    extension Binary.Parseable where Self: RawRepresentable, Self.RawValue: FixedWidthInteger {

        @inlinable
        public static func parse<Source: RangeReplaceableCollection>(
            from source: inout Source
        ) throws(Binary.Parse.Failure) -> Self
        where Source.Element == Byte {
            guard let raw = RawValue(consuming: &source, endianness: .little) else {
                throw .insufficient(needed: MemoryLayout<RawValue>.size)
            }
            guard let value = Self(rawValue: raw) else { throw .outOfRange }
            return value
        }

        @inlinable
        public init?(bytes: [Byte], endianness: Binary.Endianness = .little) {
            guard let raw = Self.RawValue(bytes: bytes, endianness: endianness) else {
                return nil
            }
            guard let value = Self(rawValue: raw) else {
                return nil
            }
            self = value
        }

    }
#endif
