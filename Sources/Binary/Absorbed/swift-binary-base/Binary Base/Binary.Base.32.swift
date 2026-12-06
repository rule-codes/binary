#if Base
    public import Byte
    public import Cardinal

    extension Binary.Base {

        public struct `32`: Sendable {

            public init() {}
        }
    }

    extension Binary.Base.`32` {

        /// The number of characters that encode `count` bytes: with a `pad`, rounded up to a whole group of 8.
        public static func count(encoding count: Cardinal, pad: Byte?) -> Cardinal {
            let bytes = Int(clamping: count)
            return Cardinal(UInt(pad == nil ? (bytes * 8 + 4) / 5 : ((bytes + 4) / 5) * 8))
        }

        /// The most bytes that `count` characters, without padding, decode to.
        public static func count(decoding count: Cardinal) -> Cardinal {
            Cardinal(UInt((Int(clamping: count) * 5) / 8))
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

#if Base
    public import Property

    extension Binary.Base.`32` {

        public static var decode: Property<Binary.Base.Decode, Self> {
            Property<Binary.Base.Decode, Self>(.init())
        }
    }
#endif

#if Base
    public import Property

    extension Binary.Base.`32` {

        public static var encode: Property<Binary.Base.Encode, Self> {
            Property<Binary.Base.Encode, Self>(.init())
        }
    }
#endif
