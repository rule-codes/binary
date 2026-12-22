#if Serializer
    import Binary
    import Byte
    import Testing

    @Suite struct `Binary.Serializer Byte Order Tests` {
        private func bytes<Value>(_ serializer: Binary.Serializer<Value>, _ value: Value) -> [Byte] {
            var output: [Byte] = []
            serializer.serialize(value, into: &output)
            return output
        }

        private func octets(_ values: [UInt8]) -> [Byte] {
            values.map(Byte.init(bitPattern:))
        }

        @Test
        func `The signed integer serializers write each byte order`() {
            #expect(bytes(Int16.serializer(endianness: .little), 0x0102) == octets([2, 1]))
            #expect(bytes(Int16.serializer(endianness: .big), 0x0102) == octets([1, 2]))
            #expect(bytes(Int32.serializer(endianness: .little), 0x0102_0304) == octets([4, 3, 2, 1]))
            #expect(bytes(Int32.serializer(endianness: .big), 0x0102_0304) == octets([1, 2, 3, 4]))
            #expect(bytes(Int64.serializer(endianness: .little), 1) == octets([1, 0, 0, 0, 0, 0, 0, 0]))
            #expect(bytes(Int64.serializer(endianness: .big), 1) == octets([0, 0, 0, 0, 0, 0, 0, 1]))
        }

        @Test
        func `The unsigned serializer writes the little end first`() {
            #expect(bytes(UInt64.serializer(endianness: .little), 1) == octets([1, 0, 0, 0, 0, 0, 0, 0]))
        }
    }
#endif
