#if Serializer
    import Binary
    import Byte
    import Tagged
    import Testing

    @Suite struct `Binary.Serializable Raw Value Tests` {
        private struct Code: RawRepresentable, Binary.Serializable {
            let rawValue: String
        }

        private struct Block: RawRepresentable, Binary.Serializable {
            let rawValue: [Byte]
        }

        private struct Octets: RawRepresentable, Binary.Serializable {
            let rawValue: [UInt8]
        }

        private enum Kind {}

        private let expected: [Byte] = [Byte(bitPattern: 0x61)]

        private func collected(_ span: borrowing Swift::Span<Byte>) -> [Byte] {
            var result: [Byte] = []
            for index in span.indices { result.append(span[index]) }
            return result
        }

        @Test
        func `Raw text, bytes and octets serialize their raw value`() {
            #expect(Code(rawValue: "a").bytes == expected)
            #expect(Block(rawValue: expected).bytes == expected)
            #expect(Octets(rawValue: [0x61]).bytes == expected)
            #expect(Code(rawValue: "a").withSpan { (span: borrowing Swift::Span<Byte>) in collected(span) } == expected)
            #expect(Block(rawValue: expected).withSpan { (span: borrowing Swift::Span<Byte>) in collected(span) } == expected)
        }

        @Test
        func `Byte collections and initializers take a serializable value`() {
            var output: ArraySlice<Byte> = []
            output.append(Code(rawValue: "a"))
            #expect(Array(output) == expected)
            #expect([Byte](Code(rawValue: "a")) == expected)
            #expect(Array(ContiguousArray<Byte>(Code(rawValue: "a"))) == expected)
        }

        @Test
        func `Tagged values and byte containers serialize their bytes`() {
            let tagged = Tagged<Kind, [Byte]>(expected)
            var output: [Byte] = []
            Tagged<Kind, [Byte]>.serialize(tagged, into: &output)
            [Byte].serialize(expected, into: &output)
            ContiguousArray<Byte>.serialize(ContiguousArray(expected), into: &output)
            ArraySlice<Byte>.serialize(expected[...], into: &output)
            #expect(output == expected + expected + expected + expected)
            #expect(Tagged<Kind, [Byte]>.withSpan(tagged) { (span: borrowing Swift::Span<Byte>) in collected(span) } == expected)
            #expect(
                ContiguousArray<Byte>.withSpan(ContiguousArray(expected)) { (span: borrowing Swift::Span<Byte>) in collected(span) }
                    == expected
            )
        }
    }
#endif
