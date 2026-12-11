#if Base
    public import Byte
    import Cardinal
    public import Property

    extension Property where Tag == Binary.Base.Encode, Base == Binary.Base.`32` {

        public func callAsFunction<Buffer: RangeReplaceableCollection>(
            _ bytes: borrowing Span<Byte>,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Binary.Base.`32`.encoding(bytes, alphabet: alphabet, pad: pad) { buffer.append($0) }
        }

        public func callAsFunction(
            _ bytes: borrowing Span<Byte>,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil
        ) -> String {
            let count = Int(clamping: Binary.Base.`32`.count(encoding: Cardinal(UInt(bytes.count)), pad: pad))
            return String(unsafeUninitializedCapacity: count) { text in
                var written = 0
                Binary.Base.`32`.encoding(bytes, alphabet: alphabet, pad: pad) { symbol in
                    unsafe text[written] = symbol.bitPattern
                    written += 1
                }
                return written
            }
        }
    }
#endif
