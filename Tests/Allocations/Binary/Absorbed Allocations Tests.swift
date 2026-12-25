#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Byte
    import Property
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `a base 32 alphabet from a string allocates nothing`() {
            Self.record("Binary.Base.`32`.Alphabet.init(_: String)", expected: 0) {
                Benchmark.consume(Binary.Base.`32`.Alphabet("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"))
            }
        }

        @Test
        func `a base 62 alphabet allocates its table`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`".utf8.map(Byte.init(bitPattern:))
            Self.record("Binary.Base.`62`.Alphabet.init(_:)", expected: 1) {
                Benchmark.consume(Binary.Base.`62`.Alphabet(alphabet))
            }
        }

        @Test
        func `decoding base 16 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./01".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: String, alphabet: [Byte]) where Base == Binary.Base.`16`, Tag == Binary.Base.Decode", expected: 3) {
                Benchmark.consume(Binary.Base.`16`.decode("!!##", alphabet: alphabet))
            }
        }

        @Test
        func `decoding base 58 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: String, alphabet: [Byte]) where Base == Binary.Base.`58`, Tag == Binary.Base.Decode", expected: 1) {
                Benchmark.consume(Binary.Base.`58`.decode("##", alphabet: alphabet))
            }
        }

        @Test
        func `decoding base 62 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: String, alphabet: [Byte]) where Base == Binary.Base.`62`, Tag == Binary.Base.Decode", expected: 1) {
                Benchmark.consume(Binary.Base.`62`.decode("##", alphabet: alphabet))
            }
        }

        @Test
        func `decoding base 85 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvw".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: String, alphabet: [Byte]) where Base == Binary.Base.`85`, Tag == Binary.Base.Decode", expected: 1) {
                Benchmark.consume(Binary.Base.`85`.decode("!!!!!", alphabet: alphabet))
            }
        }

        @Test
        func `decoding base 64 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`ab".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: String, alphabet: [Byte], pad: Byte?)", expected: 3) {
                Benchmark.consume(Binary.Base.`64`.decode("!!!!", alphabet: alphabet, pad: nil))
            }
        }

        @Test
        func `encoding base 16 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./01".utf8.map(Byte.init(bitPattern:))
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: [Byte], alphabet: [Byte])", expected: 2) {
                Benchmark.consume(Binary.Base.`16`.encode(bytes, alphabet: alphabet))
            }
        }

        @Test
        func `encoding base 64 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`ab".utf8.map(Byte.init(bitPattern:))
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: [Byte], alphabet: [Byte], pad: Byte?)", expected: 2) {
                Benchmark.consume(Binary.Base.`64`.encode(bytes, alphabet: alphabet, pad: nil))
            }
        }

        @Test
        func `encoding base 58 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: UInt64, alphabet: [Byte]) where Base == Binary.Base.`58`, Tag == Binary.Base.Encode", expected: 1) {
                Benchmark.consume(Binary.Base.`58`.encode(UInt64(1), alphabet: alphabet))
            }
        }

        @Test
        func `encoding base 62 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: UInt64, alphabet: [Byte]) where Base == Binary.Base.`62`, Tag == Binary.Base.Encode", expected: 1) {
                Benchmark.consume(Binary.Base.`62`.encode(UInt64(1), alphabet: alphabet))
            }
        }

        @Test
        func `encoding base 85 with an alphabet`() {
            let alphabet: [Byte] = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvw".utf8.map(Byte.init(bitPattern:))
            Self.record("Property.callAsFunction(_: UInt64, alphabet: [Byte]) where Base == Binary.Base.`85`, Tag == Binary.Base.Encode", expected: 1) {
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
