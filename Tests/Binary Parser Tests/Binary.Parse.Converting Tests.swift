#if Parser
    import Binary
    import Byte
    import Cardinal
    import Index
    import Parser
    import Tagged
    import Testing

    @testable import Binary_Parser

    @Suite struct `Binary.Parse.Converting Tests` {
        private enum Kind: UInt16, Binary.Parseable {
            case one = 1
        }

        private func octets(_ values: [UInt8]) -> [Byte] {
            values.map(Byte.init(bitPattern:))
        }

        @Test
        func `Converting reads the source width and narrows to the target`() throws {
            let parser = Binary.Parse.Converting<UInt16, UInt8>(endianness: .big)
            var input = octets([0, 5])[...]
            #expect(try parser.parse(&input) == 5)
            var little = octets([5, 0])[...]
            #expect(try Binary.Parse.Converting<UInt16, UInt8>(endianness: .little).parse(&little) == 5)
            var wide = octets([1, 0])[...]
            #expect(throws: Binary.Parse.Converting<UInt16, UInt8>.Error.self) { try parser.parse(&wide) }
            #expect(Binary.Parse.Converting<UInt16, UInt8>.Error.overflow(source: 256).description.contains("256"))
            #expect(Binary.Parse.Converting<UInt16, UInt8>.Error.endOfInput(expected: "2 bytes").description.contains("2 bytes"))
        }

        @Test
        func `Validated reads a raw value that names a case`() throws {
            let parser = Binary.Parse.Validated<Kind>(endianness: .little)
            var input = octets([1, 0])[...]
            #expect(try parser.parse(&input) == .one)
            var big = octets([0, 1])[...]
            #expect(try Binary.Parse.Validated<Kind>(endianness: .big).parse(&big) == .one)
            var unknown = octets([2, 0])[...]
            #expect(throws: Binary.Parse.Validated<Kind>.Error.self) { try parser.parse(&unknown) }
            #expect(Binary.Parse.Validated<Kind>.Error.invalid(rawValue: 2).description.contains("2"))
            #expect(Binary.Parse.Validated<Kind>.Error.endOfInput(expected: "2 bytes").description.contains("2 bytes"))
        }

        @Test
        func `Variable reads a chosen width and extends the sign`() throws {
            let width = Index<Byte>.Count(Cardinal(2 as UInt))
            var input = octets([0xFE, 0xFF])[...]
            #expect(try #require(Binary.Parse.Variable<Int32>(count: width, endianness: .little)).parse(&input) == -2)
            var big = octets([0xFF, 0xFE])[...]
            #expect(try #require(Binary.Parse.Variable<Int32>(count: width, endianness: .big)).parse(&big) == -2)
        }

        @Test
        func `Variable refuses a width of no bytes and one wider than its integer`() {
            #expect(Binary.Parse.Variable<UInt16>(count: 0, endianness: .big) == nil)
            #expect(Binary.Parse.Variable<UInt16>(count: 1, endianness: .big) != nil)
            #expect(Binary.Parse.Variable<UInt16>(count: 2, endianness: .big) != nil)
            #expect(Binary.Parse.Variable<UInt16>(count: 3, endianness: .big) == nil)
            #expect(Binary.Parse.Variable<UInt16>(count: Index<Byte>.Count(Cardinal(UInt.max)), endianness: .big) == nil)
        }

        @Test(arguments: [1, 2, 3, 7, 8] as [UInt], [0x00, 0x01, 0x7F, 0x80, 0xFF] as [UInt8])
        func `Variable gives the value of its bytes filled up to the whole integer`(width: UInt, first: UInt8) throws {
            let size = Int(width)
            let bytes = [Byte(bitPattern: first)] + (1..<size).map { Byte(bitPattern: 0xE0 &+ UInt8($0)) }
            let missing = 8 - size
            let signed = octets(Array(repeating: first >= 0x80 ? 0xFF : 0x00, count: missing)) + bytes
            let unsigned = octets(Array(repeating: 0x00, count: missing)) + bytes
            let count = Index<Byte>.Count(Cardinal(width))
            for endianness in [Binary.Endianness.big, .little] {
                let source = (endianness == .big ? bytes : bytes.reversed()) + octets([0x99])
                var input = source[...]
                let integer = try #require(Binary.Parse.Variable<Int64>(count: count, endianness: endianness))
                #expect(try integer.parse(&input) == Int64(bytes: signed, endianness: .big))
                #expect(input == octets([0x99])[...])
                input = source[...]
                let magnitude = try #require(Binary.Parse.Variable<UInt64>(count: count, endianness: endianness))
                #expect(try magnitude.parse(&input) == UInt64(bytes: unsigned, endianness: .big))
                input = source.prefix(size - 1)
                #expect(throws: Parser.First.Error.unexpected(expected: "\(size) bytes for variable-width integer")) {
                    try integer.parse(&input)
                }
                #expect(input == source.prefix(size - 1))
            }
        }

        @Test
        func `A fixed-width parser says how many bytes a short input lacks and leaves it as it was`() {
            var input = octets([1])[...]
            #expect(throws: Binary.Parse.Converting<UInt16, UInt8>.Error.endOfInput(expected: "2 bytes for UInt16")) {
                try Binary.Parse.Converting<UInt16, UInt8>(endianness: .big).parse(&input)
            }
            #expect(throws: Binary.Parse.Validated<Kind>.Error.endOfInput(expected: "2 bytes for UInt16")) {
                try Binary.Parse.Validated<Kind>(endianness: .big).parse(&input)
            }
            #expect(throws: Parser.First.Error.unexpected(expected: "2 bytes for UInt16")) {
                _ = try InlineArray<1, UInt16>(parsing: &input, endianness: .big)
            }
            #expect(input == octets([1])[...])
        }

        @Test
        func `A raw representable names what is wrong with its source`() throws {
            var short = octets([1])
            #expect(throws: Binary.Parse.Failure.insufficient(needed: 2)) { try Kind.parse(from: &short) }
            #expect(short == octets([1]))
            var unknown = octets([2, 0, 9])
            #expect(throws: Binary.Parse.Failure.outOfRange) { try Kind.parse(from: &unknown) }
            #expect(unknown == octets([9]))
            #expect(Kind(bytes: octets([2, 0])) == nil)
            #expect(Kind(bytes: octets([1, 0])) == .one)
            var named = octets([2, 0])[...]
            #expect(throws: Binary.Machine.Fault.outOfRange) { try Kind.parser.parse(&named) }
        }

        @Test
        func `The whole input is the value, or an error says what remains`() {
            let parser = Binary.Parse.Converting<UInt16, UInt16>(endianness: .big)
            #expect(throws: Either<Binary.Parse.Converting<UInt16, UInt16>.Error, Binary.Parse.Error>.right(.end(remaining: 1))) {
                try parser.parse.whole(octets([0, 7, 9]))
            }
            #expect(throws: Either<Binary.Parse.Converting<UInt16, UInt16>.Error, Binary.Parse.Error>.left(.endOfInput(expected: "2 bytes for UInt16"))) {
                try parser.parse.whole(octets([0]))
            }
        }

        @Test
        func `Inline reads a fixed number of integers`() throws {
            var input = octets([1, 0, 2, 0])[...]
            let values = try Binary.Parse.Inline<2, UInt16>(endianness: .little).parse(&input)
            #expect(values[0] == 1)
            #expect(values[1] == 2)
            var big = octets([0, 3])[...]
            let one = try InlineArray<1, UInt16>(parsing: &big, endianness: .big)
            #expect(one[0] == 3)
        }

        @Test
        func `A parser can be asked for a prefix or for the whole input`() throws {
            let parser = Binary.Parse.Converting<UInt16, UInt16>(endianness: .big)
            let prefix = try parser.parse.prefix(octets([0, 7, 9]))
            #expect(prefix.value == 7)
            #expect(prefix.count == Index<Byte>.Count(Cardinal(2 as UInt)))
            #expect(try Binary.Parse.Access(parser).whole(octets([0, 7])) == 7)
            #expect(throws: (any Swift.Error).self) { try parser.parse.whole(octets([0, 7, 9])) }
        }

        @Test
        func `A raw representable and a tagged value parse from a byte source`() throws {
            var source = octets([1, 0])
            #expect(try Kind.parse(from: &source) == .one)
            var tagged = octets([1, 0])
            let value = try Tagged<Kind, Kind>.parse(from: &tagged)
            #expect(value.underlying == .one)
        }
    }
#endif
