#if Parser
    public import Binary
    import Byte
    import Cardinal
    import Cursor
    import Ordinal

    extension RawRepresentable where RawValue: FixedWidthInteger {

        public static var parser: Binary.Parser<Self> {
            Binary.Parser { input throws(Binary.Machine.Fault) in
                guard let raw = RawValue(consuming: &input, endianness: .little) else {
                    throw .insufficientBytes(
                        need: Index<Byte>.Count(Cardinal(UInt(MemoryLayout<RawValue>.size))),
                        have: Index<Byte>.Count(Cardinal(UInt(input.count)))
                    )
                }
                guard let value = Self(rawValue: raw) else {
                    throw .outOfRange
                }
                return value
            }
        }
    }
#endif
