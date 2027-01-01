#if Base
    import Binary
    import Byte
    import Testing

    @Suite struct `Binary.Base.Runs Tests` {
        @Test(arguments: [1, 7, 11, 13, 37, 101])
        func `an alphabet in any order writes the symbol of each value`(stride: Int) throws {
            try Self.check(Binary.Base.`16`.Alphabet(Self.symbols(16, stride: stride).span), width: 4)
            try Self.check(Binary.Base.`32`.Alphabet(Self.symbols(32, stride: stride).span), width: 5)
            try Self.check(Binary.Base.`64`.Alphabet(Self.symbols(64, stride: stride).span), width: 6)
        }
    }

    extension `Binary.Base.Runs Tests` {
        static func symbols(_ count: Int, stride: Int) -> [Byte] {
            (0..<count).map { place in
                let code = UInt8(truncatingIfNeeded: 0xC3 &+ place &* stride)
                return Byte(bitPattern: code == 0x3D ? 0x03 : code)
            }
        }

        static func check<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>?, width: Int) throws {
            let alphabet = try #require(alphabet)
            let input = (0..<600).map { UInt8(truncatingIfNeeded: $0 &* 167 &+ $0 / 256) }

            for length in [0, 1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 255, 600] {
                var expected: [Byte] = []
                var word = 0
                var held = 0
                for byte in input.prefix(length) {
                    word = (word << 8 | Int(byte)) & 0xFFFF
                    held += 8
                    while held >= width {
                        held -= width
                        expected.append(try #require(alphabet.symbol(of: UInt8(word >> held & (1 << width - 1)))))
                    }
                }
                if held > 0 {
                    let last = word << (width - held) & (1 << width - 1)
                    expected.append(try #require(alphabet.symbol(of: UInt8(last))))
                }

                let text: [Byte] = input.prefix(length).map(Byte.init(bitPattern:))
                var written: [Byte] = []
                alphabet.encode(text) { piece in
                    for index in piece.indices { written.append(piece[index]) }
                }
                #expect(written == expected)
            }
        }
    }
#endif
