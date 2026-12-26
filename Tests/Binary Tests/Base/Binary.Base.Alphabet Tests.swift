#if Base
    import Binary
    import Byte
    import Cardinal
    import Ordinal
    import Testing

    @Suite struct `Binary.Base.Alphabet Tests` {
        @Test func `a symbol stands for its place in the alphabet`() {
            let alphabet = Binary.Base.`16`.Alphabet("ghijklmnopqrstuv")

            #expect(alphabet.symbols == [Byte](utf8: "ghijklmnopqrstuv"))
            #expect(alphabet.value(of: Byte(bitPattern: 0x67)) == 0)
            #expect(alphabet.value(of: Byte(bitPattern: 0x76)) == 15)
            #expect(alphabet.value(of: Byte(bitPattern: 0x47)) == nil)
        }

        @Test func `each value of the alphabet has its symbol`() {
            let alphabet = Binary.Base.`16`.Alphabet("ghijklmnopqrstuv")

            #expect(alphabet.symbol(of: 0) == Byte(bitPattern: 0x67))
            #expect(alphabet.symbol(of: 15) == Byte(bitPattern: 0x76))
        }

        @Test func `with case ignored both cases of a letter stand for one value`() {
            let alphabet = Binary.Base.`16`.Alphabet("0123456789abcdef", case: .ignored)

            #expect(alphabet.value(of: Byte(bitPattern: 0x41)) == 10)
            #expect(alphabet.value(of: Byte(bitPattern: 0x61)) == 10)
            #expect(alphabet.value(of: Byte(bitPattern: 0x40)) == nil)
        }

        @Test func `alphabets with the same symbols and the same regard to case are equal`() {
            let symbols = [Byte](utf8: "0123456789abcdef")

            #expect(Binary.Base.`16`.Alphabet(symbols.span) == Binary.Base.`16`.Alphabet("0123456789abcdef"))
            #expect(Binary.Base.`16`.Alphabet(symbols.span) != Binary.Base.`16`.Alphabet("0123456789abcdef", case: .ignored))
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test func `an alphabet of another count is refused`() async {
                await #expect(processExitsWith: .failure) { _ = Binary.Base.`16`.Alphabet("0123456789abcde") }
            }

            @Test func `a symbol that stands twice is refused`() async {
                await #expect(processExitsWith: .failure) { _ = Binary.Base.`16`.Alphabet("0123456789abcdee") }
            }

            @Test func `both cases of a letter are one symbol when case is ignored`() async {
                await #expect(processExitsWith: .failure) {
                    _ = Binary.Base.`16`.Alphabet("0123456789abcdeE", case: .ignored)
                }
            }

            @Test func `a pad that is a symbol is refused`() async {
                await #expect(processExitsWith: .failure) {
                    _ = Binary.Base.`16`.Alphabet("0123456789abcdef").encode([Byte(bitPattern: 1)], pad: Byte(bitPattern: 0x30))
                }
            }
        #endif

        static let pad = Byte(bitPattern: 0x2A)
        static let lengths = Array(0...130) + [239, 240, 241, 480, 1025]

        static func bytes(_ count: Int) -> [Byte] {
            (0..<count).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0 &* 167 &+ $0 / 7)) }
        }

        static func definition(_ bytes: [Byte], _ symbols: [Byte], bits: Int, pad: Byte?) -> [Byte] {
            let digits = bytes.flatMap { byte in (0..<8).map { byte.bitPattern >> (7 - $0) & 1 } }
            var text = stride(from: 0, to: digits.count, by: bits).map { start in
                symbols[Int((0..<bits).reduce(0) { $0 << 1 | (start + $1 < digits.count ? digits[start + $1] : 0) })]
            }
            let group = [4: 2, 5: 8, 6: 4][bits] ?? 1
            while let pad, !text.count.isMultiple(of: group) { text.append(pad) }
            return text
        }

        static func written<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>) {
            for length in lengths {
                let bytes = bytes(length)
                for pad in [nil, pad] {
                    let expected = definition(bytes, alphabet.symbols, bits: bits, pad: pad)
                    let text = String(decoding: expected, as: UTF8.self)
                    var appended = "é"
                    alphabet.encode(bytes, into: &appended, pad: pad)
                    var pieces: [Byte] = []
                    alphabet.encode(bytes.lazy.map { $0 }, pad: pad) { piece in
                        for place in piece.indices { pieces.append(piece[place]) }
                    }
                    let spanned = [Byte](capacity: expected.count) { alphabet.encode(bytes.span, into: &$0, pad: pad) }
                    let written = [Byte](capacity: expected.count) { alphabet.encode(bytes, into: &$0, pad: pad) }

                    #expect(alphabet.encode(bytes, pad: pad) == text)
                    #expect(appended == "é" + text)
                    #expect(pieces == expected)
                    #expect(spanned == expected)
                    #expect(written == expected)
                    #expect(alphabet.length(encoding: Cardinal(UInt(length)), pad: pad) == Cardinal(UInt(expected.count)))
                }
            }
        }

        @Test func `bytes of every length are written as the definition says, by every route`() {
            Self.written(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv"))
            Self.written(Binary.Base.`32`.Alphabet("!\"#$%&'()+,-./0123456789:;<=>?@A"))
            Self.written(Binary.Base.`64`.Alphabet("./0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"))
        }

        @Test func `text is written after what the caller's memory holds`() {
            let written = [Byte](capacity: 3) { output in
                output.append(Byte(bitPattern: 0x3E))
                Binary.Base.`16`.Alphabet("0123456789abcdef").encode([Byte(bitPattern: 0xA5)], into: &output)
            }

            #expect(written == [Byte](utf8: ">a5"))
        }

        static let alphabet = Binary.Base.`64`.Alphabet("./0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")

        static func read<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>) throws {
            for length in lengths {
                let bytes = bytes(length)
                for padding in [Binary.Base.Padding.absent, .optional(pad), .required(pad)] {
                    let text = alphabet.encode(bytes, pad: padding == .absent ? nil : pad)
                    let symbols = [Byte](utf8: text)
                    var pieces: [Byte] = []
                    try alphabet.decode(text, padding: padding) { piece in
                        for place in piece.indices { pieces.append(piece[place]) }
                    }
                    let spanned = try [Byte](capacity: length) { output throws(Binary.Base.Decode.Error) in
                        try alphabet.decode(symbols.span, into: &output, padding: padding)
                    }

                    #expect(try alphabet.decode(text, padding: padding) == bytes)
                    #expect(try alphabet.decode(symbols.lazy.map { $0 }, padding: padding) == bytes)
                    #expect(pieces == bytes)
                    #expect(spanned == bytes)
                    #expect(alphabet.capacity(decoding: Cardinal(UInt(symbols.count))) >= Cardinal(UInt(length)))
                }
            }
        }

        @Test func `what was written is read back, by every route`() throws {
            try Self.read(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv"))
            try Self.read(Binary.Base.`32`.Alphabet("!\"#$%&'()+,-./0123456789:;<=>?@A"))
            try Self.read(Self.alphabet)
        }

        @Test(
            arguments: [
                ("6E**", .required(pad), nil), ("6E**", .optional(pad), nil), ("6E", .optional(pad), nil), ("6E", .absent, nil),
                ("6E", .required(pad), .length(2)), ("6E*", .optional(pad), .length(3)), ("6", .absent, .length(1)),
                ("6E**", .absent, .character(pad, at: 2)), ("6***", .optional(pad), .character(pad, at: 1)),
                ("6E**6E**", .required(pad), .character(Byte(bitPattern: 0x36), at: 4)),
                ("6E*6", .required(pad), .character(Byte(bitPattern: 0x36), at: 3)),
            ] as [(String, Binary.Base.Padding, Binary.Base.Decode.Error?)]
        )
        func `a pad is required, optional or absent, and a refusal names the length or the byte and its place`(
            text: String,
            padding: Binary.Base.Padding,
            expected: Binary.Base.Decode.Error?
        ) {
            var found: Binary.Base.Decode.Error?
            do throws(Binary.Base.Decode.Error) { try Self.alphabet.decode(text, padding: padding) { _ in } } catch { found = error }

            #expect(found == expected)
        }

        @Test func `bits that no byte takes are zero unless any are allowed`() throws {
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x46), at: 1)) { try Self.alphabet.decode("6F") }
            #expect(try Self.alphabet.decode("6F", trailing: .any) == Self.alphabet.decode("6E"))
        }

        @Test func `a byte the caller passes over counts for the place of a later fault`() throws {
            let line = Byte(bitPattern: 0x0A)
            let bytes = try Self.alphabet.decode("6AAA6AAA")

            #expect(try Self.alphabet.decode("6A\nAA6A\nAA\n", skipping: { $0 == line }) == bytes)
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 3)) {
                try Self.alphabet.decode("6A\n!A", skipping: { $0 == line })
            }
        }

        @Test func `a byte outside the alphabet is refused where the caller passes over nothing`() {
            let text = [Byte](utf8: "6A!A")
            let expected = Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 2)

            #expect(throws: expected) { try Self.alphabet.decode(text) }
            #expect(throws: expected) { try Self.alphabet.decode(text) { _ in } }
        }

        @Test func `a refused text leaves the caller's memory as it was`() {
            let symbols = [Byte](utf8: "6AAA6AAA6!AA")
            let written = [Byte](capacity: 16) { output in
                output.append(Self.pad)
                #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 9)) {
                    try Self.alphabet.decode(symbols.span, into: &output)
                }
            }

            #expect(written == [Self.pad])
        }
    }
#endif
