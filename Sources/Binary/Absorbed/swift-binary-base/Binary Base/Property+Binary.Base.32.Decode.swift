#if Base
    public import Byte
    public import Property

    extension Property where Tag == Binary.Base.Decode, Base == Binary.Base.`32` {

        /// Appends the bytes of the Base 32 text `text`, as UTF-8 code units, to `buffer`, which the caller owns.
        ///
        /// It makes no allocation of its own: the only one is `buffer`'s, when it grows. Reserve
        /// ``Binary/Base/32/count(decoding:)`` of the text's count to make none. Trailing `pad` bytes are skipped.
        /// When it throws, `buffer` holds the bytes decoded before the failing code unit.
        public func callAsFunction<Buffer: RangeReplaceableCollection>(
            _ text: borrowing Span<UInt8>,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil,
            into buffer: inout Buffer
        ) throws(Binary.Base.Decode.Error) where Buffer.Element == Byte {
            try Binary.Base.`32`.decoding(text, alphabet: alphabet, pad: pad) { buffer.append($0) }
        }

        /// The bytes of the Base 32 text `text`, or `nil` when a character is not in the alphabet.
        ///
        /// One allocation: the array it returns.
        public func callAsFunction(
            _ text: borrowing String,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil
        ) -> [Byte]? {
            let span = text.utf8Span.span
            do throws(Binary.Base.Decode.Error) {
                return try [Byte](capacity: Binary.Base.`32`.count(decoding: span.count)) {
                    (output: inout OutputSpan<Byte>) throws(Binary.Base.Decode.Error) in
                    try Binary.Base.`32`.decoding(span, alphabet: alphabet, pad: pad) { output.append($0) }
                }
            } catch {
                return nil
            }
        }
    }

    extension Binary.Base.`32` {

        /// Calls `emit` with each byte of the Base 32 text `text`, in order, after skipping trailing `pad` bytes.
        internal static func decoding(
            _ text: borrowing Span<UInt8>,
            alphabet: borrowing Alphabet,
            pad: Byte?,
            _ emit: (Byte) -> Void
        ) throws(Binary.Base.Decode.Error) {
            var end = text.count
            if let pad {
                while end > 0, text[end - 1] == pad.bitPattern { end -= 1 }
            }
            var buffer: UInt64 = 0
            var bits = 0
            for i in 0..<end {
                let digit = alphabet.digits[Int(text[i])]
                guard digit != 0xFF else { throw .character(at: i) }
                buffer = (buffer << 5) | UInt64(digit)
                bits += 5
                if bits >= 8 {
                    bits -= 8
                    emit(Byte(bitPattern: UInt8(truncatingIfNeeded: buffer >> UInt64(bits))))
                }
            }
        }
    }
#endif
