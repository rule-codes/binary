#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Binary_Parser
    import Byte
    import Benchmark
    import Span
    import Tagged
    import Testing

    private enum Marker: UInt8 {
        case zero
    }

    private enum Word: UInt16, Binary.Parseable {
        case zero
    }

    extension Allocations {
        @Test
        func `a program of a byte allocates 2 times`() {
            Self.record("Binary.Machine.take1(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.take1(in: &builder) })
            }
        }

        @Test
        func `a program of taken bytes allocates 2 times`() {
            Self.record("Binary.Machine.take(_:in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.take(2, in: &builder) })
            }
        }

        @Test
        func `a program of skipped bytes allocates 2 times`() {
            Self.record("Binary.Machine.skip(_:in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.skip(2, in: &builder) })
            }
        }

        @Test
        func `a program of an expected byte allocates 2 times`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            Self.record("Binary.Machine.byte(_:in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.byte(bytes[0], in: &builder) })
            }
        }

        @Test
        func `a program of expected bytes allocates 2 times`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            Self.record("Binary.Machine.bytes(_:in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.bytes(bytes, in: &builder) })
            }
        }

        @Test
        func `a program of the end allocates 2 times`() {
            Self.record("Binary.Machine.end(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.end(in: &builder) })
            }
        }

        @Test
        func `a program of one u8 allocates 2 times`() {
            Self.record("Binary.Machine.u8(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u8(in: &builder) })
            }
        }

        @Test
        func `a program of one u16le allocates 2 times`() {
            Self.record("Binary.Machine.u16le(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u16le(in: &builder) })
            }
        }

        @Test
        func `a program of one u16be allocates 2 times`() {
            Self.record("Binary.Machine.u16be(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u16be(in: &builder) })
            }
        }

        @Test
        func `a program of one u32le allocates 2 times`() {
            Self.record("Binary.Machine.u32le(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u32le(in: &builder) })
            }
        }

        @Test
        func `a program of one u32be allocates 2 times`() {
            Self.record("Binary.Machine.u32be(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u32be(in: &builder) })
            }
        }

        @Test
        func `a program of one u64le allocates 2 times`() {
            Self.record("Binary.Machine.u64le(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u64le(in: &builder) })
            }
        }

        @Test
        func `a program of one u64be allocates 2 times`() {
            Self.record("Binary.Machine.u64be(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u64be(in: &builder) })
            }
        }

        @Test
        func `a program of one i8 allocates 2 times`() {
            Self.record("Binary.Machine.i8(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i8(in: &builder) })
            }
        }

        @Test
        func `a program of one i16le allocates 2 times`() {
            Self.record("Binary.Machine.i16le(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i16le(in: &builder) })
            }
        }

        @Test
        func `a program of one i16be allocates 2 times`() {
            Self.record("Binary.Machine.i16be(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i16be(in: &builder) })
            }
        }

        @Test
        func `a program of one i32le allocates 2 times`() {
            Self.record("Binary.Machine.i32le(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i32le(in: &builder) })
            }
        }

        @Test
        func `a program of one i32be allocates 2 times`() {
            Self.record("Binary.Machine.i32be(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i32be(in: &builder) })
            }
        }

        @Test
        func `a program of one i64le allocates 2 times`() {
            Self.record("Binary.Machine.i64le(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i64le(in: &builder) })
            }
        }

        @Test
        func `a program of one i64be allocates 2 times`() {
            Self.record("Binary.Machine.i64be(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.i64be(in: &builder) })
            }
        }

        @Test
        func `a program of one uleb128 allocates 2 times`() {
            Self.record("Binary.Machine.uleb128(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.uleb128(in: &builder) })
            }
        }

        @Test
        func `a program of one sleb128 allocates 2 times`() {
            Self.record("Binary.Machine.sleb128(in:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.sleb128(in: &builder) })
            }
        }

        @Test
        func `a program of a value allocates 5 times`() {
            Self.record("Binary.Machine.pure(_:in:)", expected: 5) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.pure(1, in: &builder) })
            }
        }

        @Test
        func `a program of a sequence allocates 8 times`() {
            Self.record("Binary.Machine.sequence(_:_:combine:in:)", expected: 8) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.sequence(Binary.Machine.u8(in: &builder), Binary.Machine.u8(in: &builder), combine: { $0 &+ $1 }, in: &builder) })
            }
        }

        @Test
        func `a program of a choice allocates 5 times`() {
            Self.record("Binary.Machine.choice(_:_:in:)", expected: 5) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.choice(Binary.Machine.u8(in: &builder), Binary.Machine.u8(in: &builder), in: &builder) })
            }
        }

        @Test
        func `a program of a repetition allocates 7 times`() {
            Self.record("Binary.Machine.many(_:in:)", expected: 7) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.many(Binary.Machine.u8(in: &builder), in: &builder) })
            }
        }

        @Test
        func `a program of a fold allocates 10 times`() {
            Self.record("Binary.Machine.fold(_:initial:combine:in:)", expected: 10) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.fold(Binary.Machine.u8(in: &builder), initial: 0, combine: { $0 &+ Int($1) }, in: &builder) })
            }
        }

        @Test
        func `a program of an optional allocates 10 times`() {
            Self.record("Binary.Machine.optional(_:in:)", expected: 10) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.optional(Binary.Machine.u8(in: &builder), in: &builder) })
            }
        }

        @Test
        func `a program of a map allocates 7 times`() {
            Self.record("Binary.Machine.Expression.map(_: (Output) -> T, in: inout Binary.Machine.Builder)", expected: 7) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u8(in: &builder).map({ Int($0) }, in: &builder) })
            }
        }

        @Test
        func `a program of a map that may fail allocates 8 times`() {
            Self.record("Binary.Machine.Expression.map(_: (Output) throws(Binary.Machine.Fault) -> T, in: inout Binary.Machine.Builder)", expected: 8) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u8(in: &builder).map({ value throws(Binary.Machine.Fault) in Int(value) }, in: &builder) })
            }
        }

        @Test
        func `a program allocates 2 times`() {
            Self.record("Binary.Machine.build(_:)", expected: 2) {
                Benchmark.consume(Binary.Machine.build { builder in Binary.Machine.u8(in: &builder) })
            }
        }

        @Test
        func `a recursive program allocates 3 times`() {
            Self.record("Binary.Machine.recursive(depth:_:)", expected: 3) {
                Benchmark.consume(Binary.Machine.recursive { (builder, _: Binary.Machine.Reference<UInt8>) in Binary.Machine.u8(in: &builder) })
            }
        }

        @Test
        func `a program that refers to itself allocates 3 times`() {
            Self.record("Binary.Machine.Reference.expression(in:)", expected: 3) {
                Benchmark.consume(Binary.Machine.recursive { (builder, nested: Binary.Machine.Reference<UInt8>) in nested.expression(in: &builder) })
            }
        }

        @Test
        func `a program within a program allocates 3 times`() {
            let parser = Binary.Machine.Parser<UInt8>.u8
            Self.record("Binary.Machine.Builder.embed(_:)", expected: 3) {
                Benchmark.consume(Binary.Machine.build { builder in builder.embed(parser) })
            }
        }

        @Test
        func `reading a byte allocates 4 times`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            let parser = Binary.Machine.Parser<UInt8>.u8
            Self.record("Binary.Machine.Parser.parse(_:)", expected: 4) {
                do {
                    var input = bytes[...]
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `a parser of a program allocates once`() {
            let parser = Binary.Machine.Parser<UInt8>.u8
            Self.record("Binary.Parser.machine(_:)", expected: 1) {
                Benchmark.consume(Binary.Parser.machine(parser))
            }
        }

        @Test
        func `reading a span allocates 5 times`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            let parser = Binary.Machine.Parser<UInt8>.u8
            Self.record("Span.`Protocol`.parse(_:)", expected: 5) {
                do {
                    Benchmark.consume(try bytes.span.parse(parser))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `reading a prefix of a span allocates 5 times`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            let parser = Binary.Machine.Parser<UInt8>.u8
            Self.record("Span.`Protocol`.parse(prefix:)", expected: 5) {
                do {
                    Benchmark.consume(try bytes.span.parse(prefix: parser))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `reading a whole span allocates 5 times`() {
            let one: [Byte] = [UInt8]([1]).map(Byte.init(bitPattern:))
            let parser = Binary.Machine.Parser<UInt8>.u8
            Self.record("Span.`Protocol`.parse(whole:)", expected: 5) {
                do {
                    Benchmark.consume(try one.span.parse(whole: parser))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `the description of an invalid value allocates once`() {
            Self.record("Binary.Parse.Validated.Error.description", expected: 1) {
                Benchmark.consume(Binary.Parse.Validated<Marker>.Error.invalid(rawValue: 9).description)
            }
        }

        @Test
        func `a parser of validated values allocates nothing`() {
            Self.record("Binary.Parse.Validated.init(endianness:)", expected: 0) {
                Benchmark.consume(Binary.Parse.Validated<Marker>(endianness: .big))
            }
        }

        @Test
        func `a validated value allocates nothing`() {
            let zeros: [Byte] = [UInt8]([0, 0]).map(Byte.init(bitPattern:))
            let parser = Binary.Parse.Validated<Marker>(endianness: .big)
            Self.record("Binary.Parse.Validated.parse(_:)", expected: 0) {
                do {
                    var input = zeros[...]
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `a parser of variable width allocates nothing`() {
            Self.record("Binary.Parse.Variable.init(count:endianness:)", expected: 0) {
                Benchmark.consume(Binary.Parse.Variable<UInt32>(count: 2, endianness: .big))
            }
        }

        @Test
        func `an integer of variable width allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            let parser = Binary.Parse.Variable<UInt32>(count: 2, endianness: .big)
            Self.record("Binary.Parse.Variable.parse(_:)", expected: 0) {
                do {
                    var input = bytes[...]
                    Benchmark.consume(try parser?.parse(&input))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `a raw value from a source allocates once`() {
            let zeros: [Byte] = [UInt8]([0, 0]).map(Byte.init(bitPattern:))
            Self.record("Binary.Parseable.parse(from:)", expected: 1) {
                do {
                    var source = zeros
                    Benchmark.consume(try Word.parse(from: &source))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `a raw value of bytes allocates nothing`() {
            let zeros: [Byte] = [UInt8]([0, 0]).map(Byte.init(bitPattern:))
            Self.record("Binary.Parseable.init(bytes:endianness:)", expected: 0) {
                Benchmark.consume(Word(bytes: zeros))
            }
        }

        @Test
        func `a tagged value from a source allocates once`() {
            let zeros: [Byte] = [UInt8]([0, 0]).map(Byte.init(bitPattern:))
            Self.record("Tagged.parse(from:)", expected: 1) {
                do {
                    var source = zeros
                    Benchmark.consume(try Tagged<Marker, Word>.parse(from: &source))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `an inline array allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            Self.record("InlineArray.init(parsing:endianness:)", expected: 0) {
                do {
                    var input = bytes[...]
                    let array = try InlineArray<1, UInt16>(parsing: &input, endianness: .big)
                    Benchmark.consume(array[0])
                } catch {
                    Benchmark.consume(0)
                }
            }
        }
    }
#endif
