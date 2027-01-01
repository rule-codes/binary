#if Base
    import Binary
    import Byte
    import Testing

    @Suite struct `Binary.Base.Values Tests` {
        @Test(arguments: [1, 7, 11, 13, 37, 101, 129, 255])
        func `an alphabet in any order reads the value of each symbol`(stride: Int) throws {
            let sixteen = Self.symbols(16, stride: stride)
            let thirtyTwo = Self.symbols(32, stride: stride)
            let sixtyFour = Self.symbols(64, stride: stride)
            try Self.check(Binary.Base.`16`.Alphabet(sixteen.span), symbols: sixteen)
            try Self.check(Binary.Base.`32`.Alphabet(thirtyTwo.span), symbols: thirtyTwo)
            try Self.check(Binary.Base.`64`.Alphabet(sixtyFour.span), symbols: sixtyFour)
        }

        @Test func `an alphabet that ignores case reads both cases`() throws {
            let alphabet = try #require(Binary.Base.`16`.Alphabet("0123456789ABCDEF", case: .ignored))
            for code in UInt8.min...UInt8.max {
                let character = Character(UnicodeScalar(code))
                let expected = character.isASCII ? character.hexDigitValue.map(UInt8.init) : nil
                #expect(alphabet.value(of: Byte(bitPattern: code)) == expected)
            }
        }
    }

    extension `Binary.Base.Values Tests` {
        static func symbols(_ count: Int, stride: Int) -> [Byte] {
            let codes = (0...count).map { UInt8(truncatingIfNeeded: 0x7E &+ $0 &* stride) }
            return codes.filter { $0 != 0x3D }.prefix(count).map(Byte.init(bitPattern:))
        }

        static func check<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>?, symbols: [Byte]) throws {
            let alphabet = try #require(alphabet)
            let codes = (UInt8.min...UInt8.max).map(Byte.init(bitPattern:))
            for code in codes {
                #expect(alphabet.value(of: code) == symbols.firstIndex(of: code).map { UInt8($0) })
            }
            let outside = try #require(codes.first { !symbols.contains($0) && $0 != Byte(bitPattern: 0x3D) })

            for length in [0, 1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 255, 600] {
                let bytes = (0..<length).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0 &* 167 &+ $0 / 256)) }
                var written: [Byte] = []
                alphabet.encode(bytes) { piece in
                    for index in piece.indices { written.append(piece[index]) }
                }
                #expect(try alphabet.decode(written) == bytes)
                if !written.isEmpty {
                    var broken = written
                    broken[broken.count / 2] = outside
                    #expect(throws: Binary.Base.Decode.Error.self) { try alphabet.decode(broken) }
                }
            }
        }
    }
#endif
