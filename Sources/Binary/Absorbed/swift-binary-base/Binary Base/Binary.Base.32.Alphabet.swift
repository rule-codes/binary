#if Base
    public import Byte

    extension Binary.Base.`32` {

        public struct Alphabet: Sendable {

            @usableFromInline internal let symbols: InlineArray<32, Byte>

            @usableFromInline internal let digits: InlineArray<256, UInt8>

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

            public init(_ symbols: borrowing String) {
                self.init(symbols.utf8Span.span)
            }
        }
    }

    extension Binary.Base.`32`.Alphabet {

        public static let standard = Self("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")

        public static let hex = Self("0123456789ABCDEFGHIJKLMNOPQRSTUV")
    }
#endif
