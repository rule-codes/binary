#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Byte
    import Property
    import Benchmark
    import Testing

    extension Allocations {
        static let hex = Binary.Base.`16`.Alphabet("0123456789abcdef")
        static let octets: [Byte] = [UInt8]([1, 2, 3]).map(Byte.init(bitPattern:))
        static let symbols: [Byte] = [Byte](utf8: "010203")

        @Test
        func `an alphabet allocates its one table`() {
            Self.record("Binary.Base.Alphabet.init(_: String, `case`: Binary.Base.Sensitivity, pad: Byte)", expected: 1) {
                Benchmark.consume(Binary.Base.`64`.Alphabet("./0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"))
            }
        }

        @Test
        func `an alphabet from a span allocates its one table`() {
            let symbols = [Byte](utf8: "0123456789abcdef")
            Self.record("Binary.Base.Alphabet.init(_: Swift::Span<Byte>, `case`: Binary.Base.Sensitivity, pad: Byte)", expected: 1) {
                Benchmark.consume(Binary.Base.`16`.Alphabet(symbols.span))
            }
        }

        @Test
        func `the symbols of an alphabet are one array`() throws {
            let hex = try #require(Self.hex)
            Self.record("Binary.Base.Alphabet.symbols", expected: 1) { Benchmark.consume(hex.symbols) }
        }

        @Test
        func `a symbol and its value allocate nothing`() throws {
            let hex = try #require(Self.hex)
            Self.record("Binary.Base.Alphabet.symbol(of:)", expected: 0) { Benchmark.consume(hex.symbol(of: 3)) }
            Self.record("Binary.Base.Alphabet.value(of:)", expected: 0) { Benchmark.consume(hex.value(of: Byte(bitPattern: 0x30))) }
        }

        @Test
        func `the sizes of text and bytes allocate nothing`() throws {
            let hex = try #require(Self.hex)
            Self.record("Binary.Base.Alphabet.length(encoding:padding:)", expected: 0) { Benchmark.consume(hex.length(encoding: 3)) }
            Self.record("Binary.Base.Alphabet.capacity(decoding:)", expected: 0) { Benchmark.consume(hex.capacity(decoding: 6)) }
        }

        @Test
        func `writing text allocates the text alone`() throws {
            let hex = try #require(Self.hex)
            Self.record("Binary.Base.Alphabet.encode(_: some Swift::Collection<Byte>, padding: Binary.Base.Padding)", expected: 0) {
                Benchmark.consume(hex.encode(Self.octets))
            }
            var text = ""
            Self.record("Binary.Base.Alphabet.encode(_: some Swift::Collection<Byte>, into: inout String, padding: Binary.Base.Padding)", expected: 0) {
                Benchmark.consume(hex.encode(Self.octets, into: &text))
            }
            Self.record("Binary.Base.Alphabet.encode(_: some Swift::Collection<Byte>, padding: Binary.Base.Padding, each: (Swift::Span<Byte>) -> Void)", expected: 0) {
                hex.encode(Self.octets) { Benchmark.consume($0.count) }
            }
        }

        @Test
        func `writing text into memory allocates that memory alone`() throws {
            let hex = try #require(Self.hex)
            Self.record("Binary.Base.Alphabet.encode(_: some Swift::Collection<Byte>, into: inout Swift::OutputSpan<Byte>, padding: Binary.Base.Padding)", expected: 1) {
                do throws(Binary.Base.Encode.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(Binary.Base.Encode.Error) in try hex.encode(Self.octets, into: &output) }
                    )
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("Binary.Base.Alphabet.encode(_: Swift::Span<Byte>, into: inout Swift::OutputSpan<Byte>, padding: Binary.Base.Padding)", expected: 1) {
                do throws(Binary.Base.Encode.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(Binary.Base.Encode.Error) in try hex.encode(Self.octets.span, into: &output) }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `reading text allocates the bytes alone`() throws {
            let hex = try #require(Self.hex)
            Self.record("Binary.Base.Alphabet.decode(_: some Swift::Collection<Byte>, padding: Binary.Base.Padding, trailing: Binary.Base.Trailing, skipping: (Byte) -> Bool)", expected: 1) {
                do throws(Binary.Base.Decode.Error) { Benchmark.consume(try hex.decode(Self.symbols)) } catch { Issue.record(error) }
            }
            Self.record("Binary.Base.Alphabet.decode(_: some StringProtocol, padding: Binary.Base.Padding, trailing: Binary.Base.Trailing, skipping: (Byte) -> Bool)", expected: 1) {
                do throws(Binary.Base.Decode.Error) { Benchmark.consume(try hex.decode("010203")) } catch { Issue.record(error) }
            }
            Self.record(
                "Binary.Base.Alphabet.decode(_: Swift::Span<Byte>, into: inout Swift::OutputSpan<Byte>, padding: Binary.Base.Padding, trailing: Binary.Base.Trailing, skipping: (Byte) -> Bool)",
                expected: 1
            ) {
                do throws(Binary.Base.Decode.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(Binary.Base.Decode.Error) in
                            try hex.decode(Self.symbols.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `reading text piece by piece allocates nothing`() throws {
            let hex = try #require(Self.hex)
            Self.record(
                "Binary.Base.Alphabet.decode(_: some Swift::Collection<Byte>, padding: Binary.Base.Padding, trailing: Binary.Base.Trailing, skipping: (Byte) -> Bool, each: (Swift::Span<Byte>) -> Void)",
                expected: 0
            ) {
                do throws(Binary.Base.Decode.Error) { try hex.decode(Self.symbols) { Benchmark.consume($0.count) } } catch { Issue.record(error) }
            }
            Self.record(
                "Binary.Base.Alphabet.decode(_: some StringProtocol, padding: Binary.Base.Padding, trailing: Binary.Base.Trailing, skipping: (Byte) -> Bool, each: (Swift::Span<Byte>) -> Void)",
                expected: 0
            ) {
                do throws(Binary.Base.Decode.Error) { try hex.decode("010203") { Benchmark.consume($0.count) } } catch { Issue.record(error) }
            }
        }

        @Test
        func `a base 62 alphabet allocates its table`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`".utf8.map(Byte.init(bitPattern:))
            Self.record("Binary.Base.Digits.init(_:)", expected: 1) {
                Benchmark.consume(Binary.Base.`62`.Alphabet(alphabet))
            }
        }

        @Test
        func `the digits of an alphabet allocate nothing`() {
            let digits = Binary.Base.`62`.Alphabet.standard
            let symbol = Byte(bitPattern: UInt8(ascii: "a"))
            Self.record("Binary.Base.Digits.encode(_:)", expected: 0) { Benchmark.consume(digits.encode(61)) }
            Self.record("Binary.Base.Digits.decode(_:)", expected: 0) { Benchmark.consume(digits.decode(symbol)) }
            Self.record("Binary.Base.Digits.isValid(_:)", expected: 0) { Benchmark.consume(digits.isValid(symbol)) }
            Self.record("Binary.Base.Digits.==(_:_:)", expected: 0) { Benchmark.consume(digits == .gmp) }
            Self.record("Binary.Base.Digits.hash(into:)", expected: 0) {
                var hasher = Hasher()
                digits.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `decoding base 58 with an alphabet`() {
            let symbols: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[".utf8.map(Byte.init(bitPattern:))
            guard let alphabet = Binary.Base.`58`.Alphabet(symbols) else {
                Issue.record("the alphabet is refused")
                return
            }
            Self.record("Property.callAsFunction(_: String, alphabet: Binary.Base.`58`.Alphabet)", expected: 0) {
                Benchmark.consume(Binary.Base.`58`.decode("##", alphabet: alphabet))
            }
        }

        @Test
        func `decoding base 62 with an alphabet`() {
            let symbols: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`".utf8.map(Byte.init(bitPattern:))
            guard let alphabet = Binary.Base.`62`.Alphabet(symbols) else {
                Issue.record("the alphabet is refused")
                return
            }
            Self.record("Property.callAsFunction(_: String, alphabet: Binary.Base.`62`.Alphabet)", expected: 0) {
                Benchmark.consume(Binary.Base.`62`.decode("##", alphabet: alphabet))
            }
        }

        @Test
        func `decoding base 85 with an alphabet`() {
            let symbols: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvw".utf8.map(Byte.init(bitPattern:))
            guard let alphabet = Binary.Base.`85`.Alphabet(symbols) else {
                Issue.record("the alphabet is refused")
                return
            }
            Self.record("Property.callAsFunction(_: String, alphabet: Binary.Base.`85`.Alphabet)", expected: 0) {
                Benchmark.consume(Binary.Base.`85`.decode("!!!!!", alphabet: alphabet))
            }
        }

        @Test
        func `encoding base 58 with an alphabet`() {
            let symbols: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[".utf8.map(Byte.init(bitPattern:))
            guard let alphabet = Binary.Base.`58`.Alphabet(symbols) else {
                Issue.record("the alphabet is refused")
                return
            }
            Self.record("Property.callAsFunction(_: UInt64, alphabet: Binary.Base.`58`.Alphabet)", expected: 1) {
                Benchmark.consume(Binary.Base.`58`.encode(UInt64(1), alphabet: alphabet))
            }
        }

        @Test
        func `encoding base 62 with an alphabet`() {
            let symbols: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`".utf8.map(Byte.init(bitPattern:))
            guard let alphabet = Binary.Base.`62`.Alphabet(symbols) else {
                Issue.record("the alphabet is refused")
                return
            }
            Self.record("Property.callAsFunction(_: UInt64, alphabet: Binary.Base.`62`.Alphabet)", expected: 1) {
                Benchmark.consume(Binary.Base.`62`.encode(UInt64(1), alphabet: alphabet))
            }
        }

        @Test
        func `encoding base 85 with an alphabet`() {
            let symbols: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvw".utf8.map(Byte.init(bitPattern:))
            guard let alphabet = Binary.Base.`85`.Alphabet(symbols) else {
                Issue.record("the alphabet is refused")
                return
            }
            Self.record("Property.callAsFunction(_: UInt64, alphabet: Binary.Base.`85`.Alphabet)", expected: 1) {
                Benchmark.consume(Binary.Base.`85`.encode(UInt64(1), alphabet: alphabet))
            }
        }

        @Test
        func `the bytes of an integer allocate their one array`() {
            Self.record("Swift::FixedWidthInteger.bytes(_:endianness:)", expected: 1) {
                Benchmark.consume(UInt32.bytes(1, endianness: .big) as [Byte])
            }
        }

        @Test
        func `a collection from bytes allocates its one buffer`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Swift::RangeReplaceableCollection.init(bytes:endianness:)", expected: 1) {
                Benchmark.consume([UInt16](bytes: bytes, endianness: .little))
            }
        }
    }
#endif
