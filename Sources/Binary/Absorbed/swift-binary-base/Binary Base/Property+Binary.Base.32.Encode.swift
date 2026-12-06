#if Base
    public import Byte
    import Cardinal
    public import Property

    extension Property where Tag == Binary.Base.Encode, Base == Binary.Base.`32` {

        /// Appends the Base 32 text of `bytes` to `buffer`, which the caller owns.
        ///
        /// It makes no allocation of its own: the only one is `buffer`'s, when it grows. Reserve
        /// ``Binary/Base/32/count(encoding:pad:)`` to make none.
        public func callAsFunction<Buffer: RangeReplaceableCollection>(
            _ bytes: borrowing Span<Byte>,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Binary.Base.`32`.encoding(bytes, alphabet: alphabet, pad: pad) { buffer.append($0) }
        }

        /// The Base 32 text of `bytes`.
        ///
        /// One allocation, the string's own, and none when the text fits in a small string (15 bytes on 64-bit).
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
