#if Base
    import Binary
    import Byte
    import Ordinal
    import Testing

    @Suite struct `Binary.Base.64 Tests` {
        static let alphabet = Binary.Base.`64`.Alphabet("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")

        @Test(arguments: [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foo", "Zm9v"), ("foob", "Zm9vYg==")])
        func `known text is written and read, padded and bare`(plain: String, text: String) throws {
            let alphabet = try #require(Self.alphabet)
            let bytes = [Byte](utf8: plain)
            let bare = String(text.prefix { $0 != "=" })

            #expect(alphabet.encode(bytes, padding: .required) == text)
            #expect(alphabet.encode(bytes) == bare)
            #expect(try alphabet.decode(text, padding: .required) == bytes)
            #expect(try alphabet.decode(bare) == bytes)
        }

        @Test func `a byte outside the alphabet is refused with its place`() throws {
            let alphabet = try #require(Self.alphabet)
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 0)) {
                try alphabet.decode("!")
            }
        }
    }
#endif
