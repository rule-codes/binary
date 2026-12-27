#if Base
    import Binary
    import Byte
    import Cardinal
    import Ordinal
    import Testing

    @Suite struct `Binary.Base.Alphabet Tests` {
        @Test func `a symbol stands for its place in the alphabet`() throws {
            let alphabet = try #require(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv"))

            #expect(alphabet.symbols == [Byte](utf8: "ghijklmnopqrstuv"))
            #expect(alphabet.value(of: Byte(bitPattern: 0x67)) == 0)
            #expect(alphabet.value(of: Byte(bitPattern: 0x76)) == 15)
            #expect(alphabet.value(of: Byte(bitPattern: 0x47)) == nil)
        }

        @Test func `each value of the alphabet has its symbol`() throws {
            let alphabet = try #require(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv"))

            #expect(alphabet.symbol(of: 0) == Byte(bitPattern: 0x67))
            #expect(alphabet.symbol(of: 15) == Byte(bitPattern: 0x76))
            #expect(alphabet.symbol(of: 16) == nil)
            #expect(alphabet.symbol(of: 255) == nil)
        }

        @Test func `with case ignored both cases of a letter stand for one value`() throws {
            let alphabet = try #require(Binary.Base.`16`.Alphabet("0123456789abcdef", case: .ignored))

            #expect(alphabet.value(of: Byte(bitPattern: 0x41)) == 10)
            #expect(alphabet.value(of: Byte(bitPattern: 0x61)) == 10)
            #expect(alphabet.value(of: Byte(bitPattern: 0x40)) == nil)
        }

        @Test func `alphabets with the same symbols and the same regard to case are equal`() {
            let symbols = [Byte](utf8: "0123456789abcdef")

            #expect(Binary.Base.`16`.Alphabet(symbols.span) == Binary.Base.`16`.Alphabet("0123456789abcdef"))
            #expect(Binary.Base.`16`.Alphabet(symbols.span) != Binary.Base.`16`.Alphabet("0123456789abcdef", case: .ignored))
        }

        @Test func `alphabets with another pad are not equal`() {
            let star = Binary.Base.`16`.Alphabet("0123456789abcdef", pad: Self.pad)

            #expect(star != nil)
            #expect(star != Binary.Base.`16`.Alphabet("0123456789abcdef"))
        }

        @Test(arguments: [
            "0123456789abcde", "0123456789abcdefg", "", "0123456789abcdee", "0123456789abcde=",
        ])
        func `symbols of another count, a symbol that stands twice and the pad as a symbol are refused`(symbols: String) {
            #expect(Binary.Base.`16`.Alphabet(symbols) == nil)
        }

        @Test func `with case ignored the other case of a symbol is that symbol again`() {
            #expect(Binary.Base.`16`.Alphabet("0123456789abcdeE", case: .ignored) == nil)
            #expect(Binary.Base.`16`.Alphabet("0123456789ABCDEe", case: .ignored) == nil)
            #expect(Binary.Base.`16`.Alphabet("0123456789abcdeE") != nil)
            #expect(Binary.Base.`16`.Alphabet("0123456789abcdef", case: .ignored, pad: Byte(bitPattern: 0x41)) == nil)
        }

        @Test func `letters alone have another case`() throws {
            let outer = try #require(Binary.Base.`16`.Alphabet("@[`{Az0123456789", case: .ignored))
            let inner = try #require(Binary.Base.`16`.Alphabet("@[`{Za0123456789", case: .ignored))

            #expect(outer.value(of: Byte(bitPattern: 0x61)) == 4)
            #expect(outer.value(of: Byte(bitPattern: 0x5A)) == 5)
            #expect(inner.value(of: Byte(bitPattern: 0x7A)) == 4)
            #expect(inner.value(of: Byte(bitPattern: 0x41)) == 5)
            #expect(inner.value(of: Byte(bitPattern: 0x40)) == 0)
        }

        @Test func `a symbol stands for four, five or six bits`() {
            #expect(Binary.Base.Alphabet<3>("01234567") == nil)
            #expect(Binary.Base.Alphabet<0>("0") == nil)
        }

        static func sizes<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>?, group: UInt128) throws {
            let alphabet = try #require(alphabet)
            let half = UInt.max / 2
            var counts: [UInt] = [0, 1, .max, .max - 1, half, half + 1, .max / 8 * 5, .max / 4 * 3]
            for step in 1...64 { counts.append(0x9E37_79B9_7F4A_7C15 &* UInt(step)) }
            for count in counts {
                let wide = UInt128(count) * 8
                let bare = (wide + UInt128(bits) - 1) / UInt128(bits)
                let padded = (bare + group - 1) / group * group

                #expect(alphabet.length(encoding: Cardinal(count)) == UInt(exactly: bare).map { Cardinal($0) })
                #expect(alphabet.length(encoding: Cardinal(count), padding: .required) == UInt(exactly: padded).map { Cardinal($0) })
                #expect(alphabet.capacity(decoding: Cardinal(count)) == Cardinal(UInt(UInt128(count) * UInt128(bits) / 8)))
            }
        }

        @Test func `the sizes hold for every count, and a length no number holds is nil`() throws {
            try Self.sizes(Binary.Base.`16`.Alphabet("0123456789abcdef"), group: 2)
            try Self.sizes(Binary.Base.`32`.Alphabet("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"), group: 8)
            try Self.sizes(Self.alphabet, group: 4)
        }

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

        static func written<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>?) throws {
            let alphabet = try #require(alphabet)
            for length in lengths {
                let bytes = bytes(length)
                for padding in [Binary.Base.Padding.absent, .optional, .required] {
                    let expected = definition(bytes, alphabet.symbols, bits: bits, pad: padding == .required ? pad : nil)
                    let text = String(decoding: expected, as: UTF8.self)
                    var appended = "é"
                    alphabet.encode(bytes, into: &appended, padding: padding)
                    var pieces: [Byte] = []
                    alphabet.encode(bytes.lazy.map { $0 }, padding: padding) { piece in
                        for place in piece.indices { pieces.append(piece[place]) }
                    }
                    let spanned = try [Byte](capacity: expected.count) { output throws(Binary.Base.Encode.Error) in try alphabet.encode(bytes.span, into: &output, padding: padding) }
                    let written = try [Byte](capacity: expected.count) { output throws(Binary.Base.Encode.Error) in try alphabet.encode(bytes, into: &output, padding: padding) }

                    #expect(alphabet.encode(bytes, padding: padding) == text)
                    #expect(appended == "é" + text)
                    #expect(pieces == expected)
                    #expect(spanned == expected)
                    #expect(written == expected)
                    #expect(alphabet.length(encoding: Cardinal(UInt(length)), padding: padding) == Cardinal(UInt(expected.count)))
                }
            }
        }

        @Test func `bytes of every length are written as the definition says, by every route`() throws {
            try Self.written(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv", pad: Self.pad))
            try Self.written(Binary.Base.`32`.Alphabet("!\"#$%&'()+,-./0123456789:;<=>?@A", pad: Self.pad))
            try Self.written(Binary.Base.`64`.Alphabet("./0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz", pad: Self.pad))
        }

        @Test func `text is written after what the caller's memory holds`() throws {
            let alphabet = try #require(Binary.Base.`16`.Alphabet("0123456789abcdef"))
            let written = try [Byte](capacity: 3) { output throws(Binary.Base.Encode.Error) in
                output.append(Byte(bitPattern: 0x3E))
                try alphabet.encode([Byte(bitPattern: 0xA5)], into: &output)
            }

            #expect(written == [Byte](utf8: ">a5"))
        }

        static let alphabet = Binary.Base.`64`.Alphabet("./0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz", pad: pad)

        static func read<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>?) throws {
            let alphabet = try #require(alphabet)
            for length in lengths {
                let bytes = bytes(length)
                for padding in [Binary.Base.Padding.absent, .optional, .required] {
                    let text = alphabet.encode(bytes, padding: padding == .absent ? .absent : .required)
                    let symbols = [Byte](utf8: text)
                    var pieces: [Byte] = []
                    try alphabet.decode(text, padding: padding) { piece in
                        for place in piece.indices { pieces.append(piece[place]) }
                    }
                    var parts: [Byte] = []
                    try alphabet.decode(symbols.lazy.map { $0 }, padding: padding) { piece in
                        for place in piece.indices { parts.append(piece[place]) }
                    }
                    let spanned = try [Byte](capacity: length) { output throws(Binary.Base.Decode.Error) in
                        try alphabet.decode(symbols.span, into: &output, padding: padding)
                    }

                    #expect(try alphabet.decode(text, padding: padding) == bytes)
                    #expect(try alphabet.decode(symbols.lazy.map { $0 }, padding: padding) == bytes)
                    #expect(pieces == bytes)
                    #expect(parts == bytes)
                    #expect(spanned == bytes)
                    #expect(alphabet.capacity(decoding: Cardinal(UInt(symbols.count))) >= Cardinal(UInt(length)))
                }
            }
        }

        @Test func `what was written is read back, by every route`() throws {
            try Self.read(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv", pad: Self.pad))
            try Self.read(Binary.Base.`32`.Alphabet("!\"#$%&'()+,-./0123456789:;<=>?@A", pad: Self.pad))
            try Self.read(Self.alphabet)
        }

        @Test(
            arguments: [
                ("6E**", .required, nil), ("6E**", .optional, nil), ("6E", .optional, nil), ("6E", .absent, nil),
                ("6E", .required, .length(2)), ("6E*", .optional, .length(3)), ("6", .absent, .length(1)),
                ("6E**", .absent, .character(pad, at: 2)), ("6***", .optional, .character(pad, at: 1)),
                ("6E**6E**", .required, .character(Byte(bitPattern: 0x36), at: 4)),
                ("6F**", .required, .character(Byte(bitPattern: 0x46), at: 1)), ("6EA", .required, .length(3)),
                ("6E*6", .required, .character(Byte(bitPattern: 0x36), at: 3)),
            ] as [(String, Binary.Base.Padding, Binary.Base.Decode.Error?)]
        )
        func `a pad is required, optional or absent, and a refusal names the length or the byte and its place`(
            text: String,
            padding: Binary.Base.Padding,
            expected: Binary.Base.Decode.Error?
        ) throws {
            let alphabet = try #require(Self.alphabet)
            var found: Binary.Base.Decode.Error?
            do throws(Binary.Base.Decode.Error) { try alphabet.decode(text, padding: padding) { _ in } } catch { found = error }

            #expect(found == expected)
        }

        @Test func `bits that no byte takes are zero unless any are allowed`() throws {
            let alphabet = try #require(Self.alphabet)
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x46), at: 1)) { try alphabet.decode("6F") }
            #expect(try alphabet.decode("6F", trailing: .any) == alphabet.decode("6E"))
        }

        @Test func `a byte the caller passes over counts for the place of a later fault`() throws {
            let alphabet = try #require(Self.alphabet)
            let line = Byte(bitPattern: 0x0A)
            let bytes = try alphabet.decode("6AAA6AAA")

            #expect(try alphabet.decode("6A\nAA6A\nAA\n", skipping: { $0 == line }) == bytes)
            #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 3)) {
                try alphabet.decode("6A\n!A", skipping: { $0 == line })
            }
        }

        @Test func `a byte outside the alphabet is refused where the caller passes over nothing`() throws {
            let alphabet = try #require(Self.alphabet)
            let text = [Byte](utf8: "6A!A")
            let expected = Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 2)

            #expect(throws: expected) { try alphabet.decode(text) }
            #expect(throws: expected) { try alphabet.decode(text) { _ in } }
        }

        @Test func `a refused text leaves the caller's memory as it was`() throws {
            let alphabet = try #require(Self.alphabet)
            let symbols = [Byte](utf8: "6AAA6AAA6!AA")
            let written = [Byte](capacity: 16) { output in
                output.append(Self.pad)
                #expect(throws: Binary.Base.Decode.Error.character(Byte(bitPattern: 0x21), at: 9)) {
                    try alphabet.decode(symbols.span, into: &output)
                }
            }

            #expect(written == [Self.pad])
        }

        static func fits<let bits: Int>(_ alphabet: Binary.Base.Alphabet<bits>?) throws {
            let alphabet = try #require(alphabet)
            for length in 1...40 {
                let bytes = bytes(length)
                let text = [Byte](utf8: alphabet.encode(bytes, padding: .required))
                let short = [Byte](capacity: text.count) { output in
                    output.append(pad)
                    #expect(throws: Binary.Base.Encode.Error.full) { try alphabet.encode(bytes, into: &output, padding: .required) }
                    #expect(throws: Binary.Base.Encode.Error.full) { try alphabet.encode(bytes.span, into: &output, padding: .required) }
                }
                let few = [Byte](capacity: length) { output in
                    output.append(pad)
                    #expect(throws: Binary.Base.Decode.Error.full) { try alphabet.decode(text.span, into: &output, padding: .required) }
                }

                #expect(short == [pad])
                #expect(few == [pad])
            }
        }

        @Test func `memory with one byte too few is refused and left as it was`() throws {
            try Self.fits(Binary.Base.`16`.Alphabet("ghijklmnopqrstuv", pad: Self.pad))
            try Self.fits(Binary.Base.`32`.Alphabet("!\"#$%&'()+,-./0123456789:;<=>?@A", pad: Self.pad))
            try Self.fits(Self.alphabet)
        }

        @Test func `text from a collection without storage is refused where only its first part fits`() throws {
            let alphabet = try #require(Self.alphabet)
            let bytes = Self.bytes(960)
            let written = [Byte](capacity: 1000) { output in
                #expect(throws: Binary.Base.Encode.Error.full) { try alphabet.encode(bytes.lazy.map { $0 }, into: &output) }
            }

            #expect(written.isEmpty)
        }

        @Test func `memory without a place takes no text and no bytes`() throws {
            let alphabet = try #require(Self.alphabet)
            var output = OutputSpan<Byte>()
            try alphabet.encode([], into: &output)
            try alphabet.decode([Byte]().span, into: &output)

            #expect(throws: Binary.Base.Encode.Error.full) { try alphabet.encode([Self.pad], into: &output) }
            #expect(throws: Binary.Base.Decode.Error.full) { try alphabet.decode([Byte](utf8: "6E").span, into: &output) }
            #expect(throws: Binary.Base.Decode.Error.character(Self.pad, at: 0)) {
                try alphabet.decode([Self.pad].span, into: &output)
            }
        }
    }
#endif
