#if Byte
    import Binary
    import Byte
    import Testing

    @Suite
    struct `RangeReplaceableCollection+Bytes Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
        @Suite(.serialized) struct Performance {}
    }

    extension `RangeReplaceableCollection+Bytes Tests`.Unit {

        @Test
        func `append single byte to buffer`() {
            var buffer: [Byte] = []
            [Byte].append(Byte(bitPattern: 0x41), to: &buffer)
            #expect(buffer == [Byte(bitPattern: 0x41)])
        }

        @Test
        func `append single byte instance method`() {
            var buffer: [Byte] = []
            buffer.append(Byte(bitPattern: 0x42))
            #expect(buffer == [Byte(bitPattern: 0x42)])
        }

        @Test
        func `append multiple single bytes`() {
            var buffer: [Byte] = []
            buffer.append(Byte(bitPattern: 0x01))
            buffer.append(Byte(bitPattern: 0x02))
            buffer.append(Byte(bitPattern: 0x03))
            #expect(
                buffer == [Byte(bitPattern: 0x01), Byte(bitPattern: 0x02), Byte(bitPattern: 0x03)]
            )
        }

        @Test
        func `append byte to ContiguousArray`() {
            var buffer: ContiguousArray<Byte> = []
            buffer.append(Byte(bitPattern: 0xFF))
            let expected: [Byte] = [Byte(bitPattern: 0xFF)]
            #expect([Byte](buffer) == expected)
        }

        @Test
        func `a bare literal appended to a UInt8 array is one byte`() {
            var bytes: [UInt8] = [0x41]
            bytes.append(0)
            #expect(bytes == [0x41, 0])
            bytes.append(UInt16(0x0302))
            #expect(bytes == [0x41, 0, 0x02, 0x03])
            bytes.append(1, endianness: .big)
            #expect(bytes.count == 4 + MemoryLayout<Int>.size)
        }
    }
#endif
