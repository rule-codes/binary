#if Parser
    import Binary
    import Byte
    import Cardinal
    import Index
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
            #expect(try Binary.Parse.Variable<Int32>(count: width, endianness: .little).parse(&input) == -2)
            var big = octets([0xFF, 0xFE])[...]
            #expect(try Binary.Parse.Variable<Int32>(count: width, endianness: .big).parse(&big) == -2)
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
