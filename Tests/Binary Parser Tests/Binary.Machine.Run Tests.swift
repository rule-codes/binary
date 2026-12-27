#if Parser
    import Binary
    import Byte
    import Cardinal
    import Index
    import Testing

    import Binary_Parser

    private struct Tape: Cursor.`Protocol`, Swift.Collection {
        typealias Element = Byte

        let bytes: [Byte]
        var startIndex = 0

        var endIndex: Int { bytes.endIndex }
        var checkpoint: Int { startIndex }

        subscript(position: Int) -> Byte { bytes[position] }

        func index(after index: Int) -> Int { index + 1 }

        mutating func seek(to checkpoint: Int) { startIndex = checkpoint }

        mutating func next() -> Byte? {
            guard startIndex < endIndex else { return nil }
            defer { startIndex += 1 }
            return bytes[startIndex]
        }
    }

    @Suite struct `Binary.Machine.Run Tests` {
        private func octets(_ values: UInt8...) -> [Byte] {
            values.map(Byte.init(bitPattern:))
        }

        private func count(_ value: UInt) -> Index<Byte>.Count {
            Index<Byte>.Count(Cardinal(value))
        }

        private func fault<Output>(
            _ parser: Binary.Machine.Parser<Output>,
            _ input: inout ArraySlice<Byte>
        ) -> Binary.Machine.Fault? {
            do throws(Binary.Machine.Fault) {
                _ = try parser.parse(&input)
                return nil
            } catch {
                return error
            }
        }

        private func nested(depth: Cardinal?) -> Binary.Machine.Parser<Int> {
            Binary.Machine.recursive(depth: depth) { builder, nested in
                let open = Binary.Machine.byte(Byte(bitPattern: 0x28), in: &builder)
                let deeper = Binary.Machine.sequence(
                    open,
                    nested.expression(in: &builder),
                    combine: { _, inner in inner + 1 },
                    in: &builder
                )
                let flat = Binary.Machine.byte(Byte(bitPattern: 0x2E), in: &builder).map({ _ in 0 }, in: &builder)
                return Binary.Machine.choice(deeper, flat, in: &builder)
            }
        }

        private func check<Integer: FixedWidthInteger>(
            _ little: Binary.Machine.Parser<Integer>,
            _ big: Binary.Machine.Parser<Integer>
        ) throws(Binary.Machine.Fault) {
            let size = MemoryLayout<Integer>.size
            let bytes = (0..<size).map { Byte(bitPattern: 0xF1 &+ UInt8($0)) }
            let expected = bytes.reduce(Integer.zero) { $0 << 8 | Integer(truncatingIfNeeded: $1.bitPattern) }
            var ordered = (bytes + octets(0x99))[...]
            #expect(try big.parse(&ordered) == expected)
            #expect(ordered == octets(0x99)[...])
            var reversed = Array(bytes.reversed())[...]
            #expect(try little.parse(&reversed) == expected)
            #expect(reversed.isEmpty)
            for parser in [little, big] {
                var short = bytes.dropLast()
                #expect(
                    fault(parser, &short)
                        == .insufficientBytes(need: count(UInt(size)), have: count(UInt(size - 1)))
                )
                #expect(short == bytes.dropLast())
            }
        }

        @Test
        func `Every integer reads all its bytes in its order and leaves a short input as it was`() throws {
            try check(.u8, .u8)
            try check(.i8, .i8)
            try check(.u16le, .u16be)
            try check(.i16le, .i16be)
            try check(.u32le, .u32be)
            try check(.i32le, .i32be)
            try check(.u64le, .u64be)
            try check(.i64le, .i64be)
        }

        @Test(arguments: [3, UInt(Int.max), UInt(Int.max) + 1, .max])
        func `Taking or skipping more than there is names both counts`(_ need: UInt) {
            var input = octets(1, 2)[...]
            let taken = Binary.Machine.build { Binary.Machine.take(count(need), in: &$0) }
            #expect(fault(taken, &input) == .insufficientBytes(need: count(need), have: 2))
            let skipped = Binary.Machine.build { Binary.Machine.skip(count(need), in: &$0) }
            #expect(fault(skipped, &input) == .insufficientBytes(need: count(need), have: 2))
            #expect(input == octets(1, 2)[...])
        }

        @Test
        func `Taking and skipping consume exactly their count`() throws {
            var input = octets(1, 2, 3, 4)[...]
            #expect(try Binary.Machine.build { Binary.Machine.take(2, in: &$0) }.parse(&input) == octets(1, 2))
            #expect(input == octets(3, 4)[...])
            try Binary.Machine.build { Binary.Machine.skip(1, in: &$0) }.parse(&input)
            #expect(input == octets(4)[...])
            #expect(try Binary.Machine.build { Binary.Machine.take(0, in: &$0) }.parse(&input) == [])
            #expect(input == octets(4)[...])
        }

        @Test
        func `Expected bytes that differ are named and stay in the input`() {
            var input = octets(1, 2)[...]
            let one = Binary.Machine.build { Binary.Machine.byte(Byte(bitPattern: 9), in: &$0) }
            #expect(
                fault(one, &input)
                    == .unexpectedByte(expected: Byte(bitPattern: 9), found: Byte(bitPattern: 1))
            )
            let two = Binary.Machine.build { Binary.Machine.bytes(octets(1, 3), in: &$0) }
            #expect(fault(two, &input) == .unexpectedBytes(expected: octets(1, 3), found: octets(1, 2)))
            let end = Binary.Machine.build { Binary.Machine.end(in: &$0) }
            #expect(fault(end, &input) == .expectedEnd(remaining: 2))
            #expect(input == octets(1, 2)[...])
        }

        @Test
        func `An empty input has no byte to take or to compare`() {
            var input = octets()[...]
            let taken = Binary.Machine.build { Binary.Machine.take1(in: &$0) }
            #expect(fault(taken, &input) == .insufficientBytes(need: 1, have: 0))
            let byte = Binary.Machine.build { Binary.Machine.byte(Byte(bitPattern: 9), in: &$0) }
            #expect(fault(byte, &input) == .insufficientBytes(need: 1, have: 0))
            let bytes = Binary.Machine.build { Binary.Machine.bytes(octets(9), in: &$0) }
            #expect(fault(bytes, &input) == .insufficientBytes(need: 1, have: 0))
        }

        @Test
        func `A choice whose alternatives all fail gives the fault of the last`() {
            let parser = Binary.Machine.build { builder in
                Binary.Machine.choice(
                    Binary.Machine.byte(Byte(bitPattern: 1), in: &builder),
                    Binary.Machine.byte(Byte(bitPattern: 2), in: &builder),
                    in: &builder
                )
            }
            var input = octets(3)[...]
            #expect(
                fault(parser, &input)
                    == .unexpectedByte(expected: Byte(bitPattern: 2), found: Byte(bitPattern: 3))
            )
        }

        @Test(arguments: [nil, Cardinal(UInt(Int.max)), Cardinal(UInt.max)] as [Cardinal?])
        func `Any depth is a limit, however large`(_ depth: Cardinal?) throws {
            var input = octets(0x28, 0x28, 0x28, 0x2E)[...]
            #expect(try nested(depth: depth).parse(&input) == 3)
        }

        @Test
        func `The depth of a parser counts the levels it is in and not those it has left`() throws {
            let parser: Binary.Machine.Parser<Int> = Binary.Machine.recursive(depth: 2) { builder, nested in
                let open = Binary.Machine.byte(Byte(bitPattern: 0x28), in: &builder)
                let children = Binary.Machine.many(nested.expression(in: &builder), in: &builder)
                let close = Binary.Machine.byte(Byte(bitPattern: 0x29), in: &builder)
                let opened = Binary.Machine.sequence(open, children, combine: { $1.reduce(1, +) }, in: &builder)
                return Binary.Machine.sequence(opened, close, combine: { count, _ in count }, in: &builder)
            }
            var siblings = octets(0x28, 0x28, 0x29, 0x28, 0x29, 0x28, 0x29, 0x29)[...]
            #expect(try parser.parse(&siblings) == 4)
            #expect(siblings.isEmpty)
        }

        @Test
        func `A reference may be followed as often in a row as the depth says`() throws {
            let bytes = octets(0x28, 0x28, 0x2E)[...]
            var fits = bytes
            #expect(try nested(depth: 4).parse(&fits) == 2)
            var over = bytes
            #expect(fault(nested(depth: 3), &over) != nil)
            let parser: Binary.Machine.Parser<Int> = Binary.Machine.recursive(depth: 0) { builder, nested in
                nested.expression(in: &builder)
            }
            var input = octets()[...]
            #expect(fault(parser, &input) == .depthExceeded(limit: 0))
        }

        @Test
        func `More frames than are reserved nest`() throws {
            let depth = 1000
            var input = ([Byte](repeating: Byte(bitPattern: 0x28), count: depth) + octets(0x2E))[...]
            #expect(try nested(depth: nil).parse(&input) == depth)
        }

        @Test
        func `Repetitions nest, and each keeps its own results`() throws {
            let parser = Binary.Machine.build { builder in
                let ones = Binary.Machine.many(Binary.Machine.byte(Byte(bitPattern: 1), in: &builder), in: &builder)
                let row = Binary.Machine.sequence(
                    ones,
                    Binary.Machine.byte(Byte(bitPattern: 0), in: &builder),
                    combine: { ones, _ in ones.count },
                    in: &builder
                )
                return Binary.Machine.many(row, in: &builder)
            }
            let bytes = octets(1, 1, 0, 0, 1, 0, 1, 1, 1)
            var slice = bytes[...]
            #expect(try parser.parse(&slice) == [2, 0, 1])
            #expect(slice == octets(1, 1, 1)[...])
            var tape = Tape(bytes: bytes)
            #expect(try parser.parse(&tape) == [2, 0, 1])
            #expect(tape.startIndex == 6)
        }

        @Test
        func `An optional or folded child that fails halfway gives its bytes back`() throws {
            let pair = Binary.Machine.build { builder in
                Binary.Machine.sequence(
                    Binary.Machine.byte(Byte(bitPattern: 1), in: &builder),
                    Binary.Machine.byte(Byte(bitPattern: 2), in: &builder),
                    combine: { _, _ in 1 },
                    in: &builder
                )
            }
            var input = octets(1, 2, 1, 3)[...]
            let folded = Binary.Machine.build { Binary.Machine.fold($0.embed(pair), initial: 0, combine: +, in: &$0) }
            #expect(try folded.parse(&input) == 1)
            #expect(input == octets(1, 3)[...])
            let several = Binary.Machine.build { Binary.Machine.many($0.embed(pair), in: &$0) }
            #expect(try several.parse(&input) == [])
            #expect(input == octets(1, 3)[...])
            let optional = Binary.Machine.build { Binary.Machine.optional($0.embed(pair), in: &$0) }
            #expect(try optional.parse(&input) == nil)
            #expect(input == octets(1, 3)[...])
        }

        @Test
        func `A choice tries its alternatives in order until one matches`() throws {
            let parser = Binary.Machine.build { builder in
                Binary.Machine.choice(
                    Binary.Machine.bytes(octets(1, 1), in: &builder),
                    Binary.Machine.bytes(octets(1, 2), in: &builder),
                    Binary.Machine.bytes(octets(1, 3), in: &builder),
                    in: &builder
                )
            }
            for last in 1...3 as ClosedRange<UInt8> {
                var input = octets(1, last, 9)[...]
                #expect(try parser.parse(&input) == octets(1, last))
                #expect(input == octets(9)[...])
            }
        }

        @Test
        func `A transform that may fail gives its value where it does not`() throws {
            let digit = Binary.Machine.build { builder in
                Binary.Machine.u8(in: &builder).map(
                    { code throws(Binary.Machine.Fault) -> Int in
                        guard (0x30...0x39).contains(code) else { throw .outOfRange }
                        return Int(code) - 0x30
                    },
                    in: &builder
                )
            }
            var input = octets(0x37, 0x41)[...]
            #expect(try digit.parse(&input) == 7)
            #expect(fault(digit, &input) == .outOfRange)
        }

        @Test
        func `A parser of whole arrays says how many bytes it left`() {
            let parser = Binary.Parser.machine(Binary.Machine.Parser<UInt8>.u8)
            #expect(throws: Binary.Machine.Fault.expectedEnd(remaining: 2)) { try parser.parse(octets(1, 2, 3)) }
        }
    }
#endif
