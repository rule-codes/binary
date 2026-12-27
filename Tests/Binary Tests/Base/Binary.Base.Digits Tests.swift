#if Base
    import Binary
    import Byte
    import Testing

    @Suite struct `Binary.Base.Digits Tests` {
        private static func symbols(_ count: Int) -> [Byte] {
            (0..<count).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0)) }
        }

        @Test
        func `Digits need one symbol for each value`() {
            #expect(Binary.Base.Digits<58>(Self.symbols(58)) != nil)
            #expect(Binary.Base.Digits<58>(Self.symbols(57)) == nil)
            #expect(Binary.Base.Digits<58>(Self.symbols(59)) == nil)
            #expect(Binary.Base.Digits<58>([]) == nil)
        }

        @Test
        func `A symbol that stands twice is refused`() {
            var symbols = Self.symbols(85)
            symbols[84] = symbols[0]
            #expect(Binary.Base.Digits<85>(symbols) == nil)
        }

        @Test
        func `A radix has two digits at least and 255 at most`() {
            #expect(Binary.Base.Digits<0>([]) == nil)
            #expect(Binary.Base.Digits<1>(Self.symbols(1)) == nil)
            #expect(Binary.Base.Digits<2>(Self.symbols(2)) != nil)
            #expect(Binary.Base.Digits<255>(Self.symbols(255)) != nil)
            #expect(Binary.Base.Digits<256>(Self.symbols(256)) == nil)
        }

        @Test
        func `A value from the radix up has no symbol`() {
            let alphabet = Binary.Base.`62`.Alphabet.standard
            #expect(alphabet.encode(61) == Byte(bitPattern: UInt8(ascii: "z")))
            #expect(alphabet.encode(62) == nil)
            #expect(alphabet.encode(.max) == nil)
        }
    }
#endif
