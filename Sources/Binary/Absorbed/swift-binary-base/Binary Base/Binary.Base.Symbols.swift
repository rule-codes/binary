#if Base
    import Byte

    extension Binary.Base {

        @usableFromInline
        final class Symbols: Sendable {

            @usableFromInline
            let symbols: InlineArray<256, Byte>

            @usableFromInline
            let values: InlineArray<256, UInt8>

            init(_ digits: some Swift.Sequence<Byte>) {
                var symbols = InlineArray<256, Byte>(repeating: Byte(bitPattern: 0))
                var values = InlineArray<256, UInt8>(repeating: .max)
                for (value, symbol) in digits.enumerated() {
                    let value = UInt8(truncatingIfNeeded: value)
                    values[Int(symbol.bitPattern)] = value
                    symbols[Int(value)] = symbol
                }
                self.symbols = symbols
                self.values = values
            }
        }
    }
#endif
