#if Base
    import Binary
    import Byte
    import Testing

    @Suite struct `Binary.Base.64 Tests` {
        private var alphabet: [Byte] {
            Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".utf8).map(Byte.init(bitPattern:))
        }

        private func octets(_ text: String) -> [Byte] {
            Array(text.utf8).map(Byte.init(bitPattern:))
        }

        @Test(arguments: [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foo", "Zm9v"), ("foob", "Zm9vYg==")])
        func `Base 64 encodes and decodes the RFC 4648 vectors`(plain: String, encoded: String) {
            let pad = Byte(bitPattern: UInt8(ascii: "="))
            #expect(Binary.Base.`64`.encode(octets(plain), alphabet: alphabet, pad: pad) == encoded)
            #expect(Binary.Base.`64`.decode(encoded, alphabet: alphabet, pad: pad) == octets(plain))
        }

        @Test
        func `Base 64 refuses a byte outside its alphabet`() {
            #expect(Binary.Base.`64`.decode("!", alphabet: alphabet) == nil)
            _ = Binary.Base.`64`()
        }

        @Test
        func `Base 62 judges a byte against a given alphabet`() {
            #expect(Binary.Base.`62`.decode.isValid(Byte(bitPattern: UInt8(ascii: "a")), alphabet: .gmp))
            #expect(!Binary.Base.`62`.decode.isValid(Byte(bitPattern: UInt8(ascii: "!")), alphabet: .gmp))
        }
    }
#endif
