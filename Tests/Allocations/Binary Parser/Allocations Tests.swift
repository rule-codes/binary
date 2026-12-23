#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Byte
    import Binary_Parser
    import Parser
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `the u8 parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u8", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt8>.u8)
            }
        }

        @Test
        func `the u16le parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u16le", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt16>.u16le)
            }
        }

        @Test
        func `the u16be parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u16be", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt16>.u16be)
            }
        }

        @Test
        func `the u32le parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u32le", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt32>.u32le)
            }
        }

        @Test
        func `the u32be parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u32be", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt32>.u32be)
            }
        }

        @Test
        func `the u64le parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u64le", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt64>.u64le)
            }
        }

        @Test
        func `the u64be parser allocates its program`() {
            Self.record("Binary.Machine.Parser.u64be", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt64>.u64be)
            }
        }

        @Test
        func `the uleb128 parser allocates its program`() {
            Self.record("Binary.Machine.Parser.uleb128", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<UInt64>.uleb128)
            }
        }

        @Test
        func `the i8 parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i8", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int8>.i8)
            }
        }

        @Test
        func `the i16le parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i16le", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int16>.i16le)
            }
        }

        @Test
        func `the i16be parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i16be", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int16>.i16be)
            }
        }

        @Test
        func `the i32le parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i32le", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int32>.i32le)
            }
        }

        @Test
        func `the i32be parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i32be", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int32>.i32be)
            }
        }

        @Test
        func `the i64le parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i64le", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int64>.i64le)
            }
        }

        @Test
        func `the i64be parser allocates its program`() {
            Self.record("Binary.Machine.Parser.i64be", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int64>.i64be)
            }
        }

        @Test
        func `the sleb128 parser allocates its program`() {
            Self.record("Binary.Machine.Parser.sleb128", expected: 2) {
                Benchmark.consume(Binary.Machine.Parser<Int64>.sleb128)
            }
        }

        @Test
        func `a parser error from a fault allocates its message`() {
            Self.record("Parser::Parser.First.Error.init(_:for:)", expected: 1) {
                Benchmark.consume(Parser::Parser.First.Error(Binary.Machine.Fault.leb128Overflow, for: "a"))
            }
        }

        @Test
        func `parsing a string copies its bytes for the body`() {
            Self.record(
                "Binary.parse(_: some StringProtocol, _: (inout ArraySlice<Byte>) throws(E) -> T)",
                expected: 1
            ) {
                Benchmark.consume(Binary.parse("A") { (input: inout ArraySlice<Byte>) in input.count })
            }
        }
    }
#endif
