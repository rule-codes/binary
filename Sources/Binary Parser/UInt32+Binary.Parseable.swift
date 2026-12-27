#if Parser
    import Binary
    import Byte

    extension UInt32: Binary.Parseable {

        public static func parse<Source: RangeReplaceableCollection>(
            from source: inout Source
        ) throws(Binary.Parse.Failure) -> UInt32
        where Source.Element == Byte {
            guard let value = UInt32(consuming: &source, endianness: .little) else {
                throw .insufficient(needed: MemoryLayout<UInt32>.size)
            }
            return value
        }
    }
#endif
