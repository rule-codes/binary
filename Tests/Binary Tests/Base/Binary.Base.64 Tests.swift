#if Base
    import Binary
    import Byte
    import Ordinal
    import Testing

    @Suite struct `Binary.Base.64 Tests` {
        static let pad = Byte(bitPattern: 0x3D)
        static let alphabet = Binary.Base.`64`.Alphabet("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")

        @Test(arguments: [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foo", "Zm9v"), ("foob", "Zm9vYg==")])
        func `known text is written and read, padded and bare`(plain: String, text: String) throws {
            let bytes = [Byte](utf8: plain)
            let bare = String(text.prefix { $0 != "=" })

            #expect(Self.alphabet.encode(bytes, pad: Self.pad) == text)
            #expect(Self.alphabet.encode(bytes) == bare)
            #expect(try Self.alphabet.decode(text, padding: .required(Self.pad)) == bytes)
            #expect(try Self.alphabet.decode(bare) == bytes)
        }

        @Test func `a byte outside the alphabet is refused with its place`() {
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 0)) {
                try Self.alphabet.decode("!")
            }
        }
    }
#endif
