#if Parser
    import Binary
    import Byte
    import Cardinal
    import Index
    import Parser
    import Testing

    @testable import Binary_Parser

    @Suite struct `Binary.Machine Tests` {
        private func octets(_ values: [UInt8]) -> [Byte] {
            values.map(Byte.init(bitPattern:))
        }

        private func parse<Value>(_ parser: Binary.Machine.Parser<Value>, _ values: [UInt8]) throws(Binary.Machine.Fault) -> Value {
            try Binary.Parser.machine(parser).parse(octets(values))
        }

        @Test
        func `Each fixed-width leaf reads its width in its byte order`() throws(Binary.Machine.Fault) {
            #expect(try parse(Binary.Machine.Parser<UInt64>.u64le, [1, 0, 0, 0, 0, 0, 0, 0]) == 1)
            #expect(try parse(Binary.Machine.Parser<Int8>.i8, [0xFF]) == -1)
            #expect(try parse(Binary.Machine.Parser<Int16>.i16le, [0xFE, 0xFF]) == -2)
            #expect(try parse(Binary.Machine.Parser<Int16>.i16be, [0xFF, 0xFE]) == -2)
            #expect(try parse(Binary.Machine.Parser<Int32>.i32le, [1, 0, 0, 0]) == 1)
            #expect(try parse(Binary.Machine.Parser<Int32>.i32be, [0, 0, 0, 1]) == 1)
            #expect(try parse(Binary.Machine.Parser<Int64>.i64le, [1, 0, 0, 0, 0, 0, 0, 0]) == 1)
            #expect(try parse(Binary.Machine.Parser<Int64>.i64be, [0, 0, 0, 0, 0, 0, 0, 1]) == 1)
        }

        @Test
        func `Taking, skipping and the end leaf consume what they name`() throws(Binary.Machine.Fault) {
            let two = Index<Byte>.Count(Cardinal(2 as UInt))
            let taken: Binary.Machine.Parser<[Byte]> = Binary.Machine.build { Binary.Machine.take(two, in: &$0) }
            #expect(try parse(taken, [7, 8]) == octets([7, 8]))
            let skipped: Binary.Machine.Parser<Void> = Binary.Machine.build { Binary.Machine.skip(two, in: &$0) }
            try parse(skipped, [7, 8])
            let ended: Binary.Machine.Parser<Void> = Binary.Machine.build { Binary.Machine.end(in: &$0) }
            try parse(ended, [])
            #expect(throws: Binary.Machine.Fault.self) { try parse(ended, [1]) }
        }

        @Test
        func `Every fault names the type and what was expected`() {
            let one = Index<Byte>.Count(Cardinal(1 as UInt))
            let byte = Byte(bitPattern: 0x2A)
            let faults: [(Binary.Machine.Fault, String)] = [
                (.insufficientBytes(need: one, have: one), "1 bytes for T, have 1"),
                (.unexpectedByte(expected: byte, found: byte), "byte 0x2a for T, found 0x2a"),
                (.unexpectedByte(expected: byte, found: nil), "found EOF"),
                (.unexpectedBytes(expected: [byte], found: []), "1 byte sequence for T"),
                (.expectedEnd(remaining: one), "end of input for T, 1 bytes remain"),
                (.predicateFailed(byte: byte), "got 0x2a"),
                (.depthExceeded(limit: 3), "within depth 3"),
                (.leb128Overflow, "LEB128"),
                (.noAlternativesMatched, "alternatives"),
                (.malformed, "well-formed"),
                (.outOfRange, "in-range"),
            ]
            for (fault, text) in faults {
                #expect("\(Parser.First.Error(fault, for: "T"))".contains(text), "\(fault)")
            }
        }

        @Test
        func `A program that gives another type than its parser says is malformed`() {
            let number: Binary.Machine.Parser<UInt8> = Binary.Machine.build { Binary.Machine.u8(in: &$0) }
            let text = Binary.Machine.Parser<Swift::String>(program: number.program, root: number.root)
            #expect(throws: Binary.Machine.Fault.malformed) { try parse(text, [1]) }
        }
    }
#endif
