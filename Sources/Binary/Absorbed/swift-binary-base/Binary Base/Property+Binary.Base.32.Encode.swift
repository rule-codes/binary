#if Base
    public import Byte
    public import Property

    extension Property where Tag == Binary.Base.Encode, Base == Binary.Base.`32` {

        /// Appends the Base 32 text of `bytes` to `buffer`, which the caller owns.
        ///
        /// It makes no allocation of its own: the only one is `buffer`'s, when it grows. Reserve
        /// ``Binary/Base/32/count(encoding:padded:)`` to make none.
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
            let count = Binary.Base.`32`.count(encoding: bytes.count, padded: pad != nil)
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

    extension Binary.Base.`32` {

        /// Calls `emit` with each symbol of the Base 32 text of `bytes`, in order.
        internal static func encoding(
            _ bytes: borrowing Span<Byte>,
            alphabet: borrowing Alphabet,
            pad: Byte?,
            _ emit: (Byte) -> Void
        ) {
            var buffer: UInt64 = 0
            var bits = 0
            var written = 0
            for i in bytes.indices {
                buffer = (buffer << 8) | UInt64(bytes[i].bitPattern)
                bits += 8
                while bits >= 5 {
                    bits -= 5
                    emit(alphabet.symbols[Int((buffer >> UInt64(bits)) & 0x1F)])
                    written += 1
                }
            }
            if bits > 0 {
                emit(alphabet.symbols[Int((buffer << UInt64(5 - bits)) & 0x1F)])
                written += 1
            }
            if let pad {
                while !written.isMultiple(of: 8) {
                    emit(pad)
                    written += 1
                }
            }
        }
    }
#endif
