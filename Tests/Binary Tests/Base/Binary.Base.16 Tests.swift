#if Base
    import Binary
    import Byte
    import Cardinal
    import Ordinal
    import Testing

    @Suite struct `Binary.Base.16 Tests` {
        static let alphabet = Binary.Base.`16`.Alphabet("0123456789ABCDEF")

        @Test func `two symbols stand for one byte, there and back`() throws {
            let alphabet = try #require(Self.alphabet)
            let bytes = ([0xDE, 0xAD, 0xBE, 0xEF] as [UInt8]).map(Byte.init(bitPattern:))

            #expect(alphabet.encode(bytes) == "DEADBEEF")
            #expect(try alphabet.decode("DEADBEEF") == bytes)
            #expect(alphabet.encode([]).isEmpty)
        }

        @Test func `an odd number of symbols is refused with its length`() throws {
            let alphabet = try #require(Self.alphabet)
            #expect(throws: Binary.Base.Decode.Error.length(3)) { try alphabet.decode("ABC") }
        }

        @Test func `a byte outside the alphabet is refused with its place`() throws {
            let alphabet = try #require(Self.alphabet)
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 2)) {
                try alphabet.decode("DE!F")
            }
        }
    }
#endif
