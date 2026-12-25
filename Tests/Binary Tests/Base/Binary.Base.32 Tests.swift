#if Base
    import Binary
    import Byte
    import Testing

    @Suite struct `Binary.Base.32 Tests` {
        static let pad = Byte(bitPattern: 0x3D)
        static let alphabet = Binary.Base.`32`.Alphabet("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")

        @Test(arguments: [
            ("", ""), ("f", "MY======"), ("fo", "MZXQ===="), ("foo", "MZXW6==="),
            ("foob", "MZXW6YQ="), ("fooba", "MZXW6YTB"), ("foobar", "MZXW6YTBOI======"),
        ])
        func `known text is written and read, padded and bare`(plain: String, text: String) throws {
            let bytes = [Byte](utf8: plain)
            let bare = String(text.prefix { $0 != "=" })

            #expect(Self.alphabet.encode(bytes, pad: Self.pad) == text)
            #expect(Self.alphabet.encode(bytes) == bare)
            #expect(try Self.alphabet.decode(text, padding: .required(Self.pad)) == bytes)
            #expect(try Self.alphabet.decode(bare) == bytes)
        }
    }
#endif
