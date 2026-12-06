#if Base
    public import Byte

    extension Binary.Base.`32` {

        /// The 32 symbols of a Base 32 alphabet, in digit order, with the digit of each byte.
        ///
        /// Both tables are held inline, so an alphabet makes no allocation: build it once and pass it to every
        /// ``Binary/Base/32/encode`` and ``Binary/Base/32/decode`` call.
        public struct Alphabet: Sendable {

            @usableFromInline internal let symbols: InlineArray<32, Byte>

            /// The digit of each byte, or `0xFF` for a byte outside the alphabet.
            @usableFromInline internal let digits: InlineArray<256, UInt8>

            /// - Precondition: `symbols` holds exactly 32 distinct bytes.
            public init(_ symbols: borrowing Span<UInt8>) {
                precondition(symbols.count == 32, "Base 32 alphabet must contain exactly 32 bytes")
                var table = InlineArray<32, Byte>(repeating: Byte(bitPattern: 0))
                var inverse = InlineArray<256, UInt8>(repeating: 0xFF)
                for digit in 0..<32 {
                    let codeUnit = symbols[digit]
                    precondition(inverse[Int(codeUnit)] == 0xFF, "Base 32 alphabet must contain distinct bytes")
                    inverse[Int(codeUnit)] = UInt8(digit)
                    table[digit] = Byte(bitPattern: codeUnit)
                }
                self.symbols = table
                self.digits = inverse
            }

            /// - Precondition: the UTF-8 of `symbols` is exactly 32 distinct bytes.
            public init(_ symbols: borrowing String) {
                self.init(symbols.utf8Span.span)
            }
        }
    }

    extension Binary.Base.`32`.Alphabet {

        /// The alphabet of RFC 4648, section 6: `A`–`Z`, then `2`–`7`.
        public static let standard = Self("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")

        /// The extended hex alphabet of RFC 4648, section 7: `0`–`9`, then `A`–`V`.
        public static let hex = Self("0123456789ABCDEFGHIJKLMNOPQRSTUV")
    }
#endif
