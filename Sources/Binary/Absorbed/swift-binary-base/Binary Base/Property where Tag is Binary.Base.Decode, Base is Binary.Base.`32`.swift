#if Base
    public import Byte
    import Cardinal
    public import Property

    extension Property where Tag == Binary.Base.Decode, Base == Binary.Base.`32` {

        public func callAsFunction<Buffer: RangeReplaceableCollection>(
            _ text: borrowing Span<UInt8>,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil,
            into buffer: inout Buffer
        ) throws(Binary.Base.Decode.Error) where Buffer.Element == Byte {
            try Binary.Base.`32`.decoding(text, alphabet: alphabet, pad: pad) { buffer.append($0) }
        }

        public func callAsFunction(
            _ text: borrowing String,
            alphabet: Binary.Base.`32`.Alphabet,
            pad: Byte? = nil
        ) -> [Byte]? {
            let span = text.utf8Span.span
            do throws(Binary.Base.Decode.Error) {
                return try [Byte](capacity: Int(clamping: Binary.Base.`32`.count(decoding: Cardinal(UInt(span.count))))) {
                    (output: inout OutputSpan<Byte>) throws(Binary.Base.Decode.Error) in
                    try Binary.Base.`32`.decoding(span, alphabet: alphabet, pad: pad) { output.append($0) }
                }
            } catch {
                return nil
            }
        }
    }
#endif
