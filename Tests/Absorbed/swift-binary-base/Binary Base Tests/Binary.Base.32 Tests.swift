#if Base
    import Binary
    import Byte
    import Cardinal
    import Testing

    enum `Binary.Base.32 Tests` {}

    extension `Binary.Base.32 Tests` {
        @Suite
        struct `Base 32 follows RFC 4648` {

            static let pad = Byte(bitPattern: 0x3D)

            static func bytes(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

            /// RFC 4648, section 10.
            static let vectors: [(String, String, String)] = [
                ("", "", ""),
                ("f", "MY======", "CO======"),
                ("fo", "MZXQ====", "CPNG===="),
                ("foo", "MZXW6===", "CPNMU==="),
                ("foob", "MZXW6YQ=", "CPNMUOG="),
                ("fooba", "MZXW6YTB", "CPNMUOJ1"),
                ("foobar", "MZXW6YTBOI======", "CPNMUOJ1E8======"),
            ]

            @Test
            func `Encode with padding gives the test vectors`() {
                for (plain, standard, hex) in Self.vectors {
                    let bytes = Self.bytes(plain)
                    #expect(Binary.Base.`32`.encode(bytes.span, alphabet: .standard, pad: Self.pad) == standard)
                    #expect(Binary.Base.`32`.encode(bytes.span, alphabet: .hex, pad: Self.pad) == hex)
                }
            }

            @Test
            func `Decode with padding gives the test vectors back`() {
                for (plain, standard, hex) in Self.vectors {
                    #expect(Binary.Base.`32`.decode(standard, alphabet: .standard, pad: Self.pad) == Self.bytes(plain))
                    #expect(Binary.Base.`32`.decode(hex, alphabet: .hex, pad: Self.pad) == Self.bytes(plain))
                }
            }

            @Test
            func `Encode without padding leaves the padding out`() {
                let bytes = Self.bytes("foobar")
                #expect(Binary.Base.`32`.encode(bytes.span, alphabet: .standard) == "MZXW6YTBOI")
                #expect(Binary.Base.`32`.decode("MZXW6YTBOI", alphabet: .standard) == bytes)
            }

            @Test
            func `Encode into a buffer appends to it`() {
                var buffer = Self.bytes(">")
                buffer.reserveCapacity(1 + Int(clamping: Binary.Base.`32`.count(encoding: Cardinal(UInt(6)), pad: Self.pad)))
                Binary.Base.`32`.encode(Self.bytes("foobar").span, alphabet: .standard, pad: Self.pad, into: &buffer)
                #expect(buffer == Self.bytes(">MZXW6YTBOI======"))
            }

            @Test
            func `Decode into a buffer appends to it`() throws {
                var buffer = Self.bytes(">")
                let text = "MZXW6YTBOI======"
                try Binary.Base.`32`.decode(text.utf8Span.span, alphabet: .standard, pad: Self.pad, into: &buffer)
                #expect(buffer == Self.bytes(">foobar"))
            }

            @Test
            func `Decode rejects a character outside the alphabet`() {
                #expect(Binary.Base.`32`.decode("MZXW!YTB", alphabet: .standard) == nil)
                var buffer: [Byte] = []
                let text = "MZXW!YTB"
                #expect(throws: Binary.Base.Decode.Error.character(at: 4)) {
                    try Binary.Base.`32`.decode(text.utf8Span.span, alphabet: .standard, into: &buffer)
                }
            }

            @Test
            func `Counts match the text`() {
                for n in 0..<20 {
                    let bytes = [Byte](repeating: Byte(bitPattern: 0xA5), count: n)
                    let padded = Binary.Base.`32`.encode(bytes.span, alphabet: .standard, pad: Self.pad)
                    let bare = Binary.Base.`32`.encode(bytes.span, alphabet: .standard)
                    #expect(padded.utf8.count == Int(clamping: Binary.Base.`32`.count(encoding: Cardinal(UInt(n)), pad: Self.pad)))
                    #expect(bare.utf8.count == Int(clamping: Binary.Base.`32`.count(encoding: Cardinal(UInt(n)), pad: nil)))
                    #expect(Binary.Base.`32`.count(decoding: Cardinal(UInt(bare.utf8.count))) == Cardinal(UInt(n)))
                    #expect(Binary.Base.`32`.decode(padded, alphabet: .standard, pad: Self.pad) == bytes)
                }
            }
        }
    }
#endif
