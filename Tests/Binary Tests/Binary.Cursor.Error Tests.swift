#if Cursor
    import Binary
    import Byte
    import Cardinal
    import Testing

    @Suite struct `Binary.Cursor.Error Tests` {
        @Test
        func `A cursor and a reader count the bytes of their storage`() {
            let bytes = [UInt8(0), 1, 2].map(Byte.init(bitPattern:))
            #expect(Binary.Cursor(storage: bytes.span).count == Cardinal(3))
            #expect(Binary.Reader(storage: bytes.span).count == Cardinal(3))
        }

        @Test
        func `Cursor and reader errors name the field at fault`() {
            #expect(__BinaryCursorError.overflow(.reader).description.contains("readerIndex"))
            #expect(__BinaryCursorError.overflow(.writer).description.contains("writerIndex"))
            #expect(__BinaryCursorError.invariant(reader: 2, writer: 1).description.contains("reader=2, writer=1"))
            #expect(__BinaryCursorError.bounds(.reader, value: 4, lower: 0, upper: 3).description.contains("0...3"))
            #expect(__BinaryReaderError.overflow.description == "readerIndex arithmetic overflow")
            #expect(__BinaryReaderError.bounds(value: 4, lower: 0, upper: 3).description.contains("was 4"))
        }
    }
#endif
