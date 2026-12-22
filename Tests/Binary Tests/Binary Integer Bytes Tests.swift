import Binary
import Byte
import Testing

@Suite struct `Binary Integer Bytes Tests` {
    private func octets(_ values: [UInt8]) -> [Byte] {
        values.map(Byte.init(bitPattern:))
    }

    @Test
    func `A byte collection is built from each integer width in little order`() {
        #expect([Byte](UInt8(1)) == octets([1]))
        #expect([Byte](Int8(-1)) == octets([0xFF]))
        #expect([Byte](UInt16(0x0102)) == octets([2, 1]))
        #expect([Byte](Int16(0x0102)) == octets([2, 1]))
        #expect([Byte](UInt32(1)) == octets([1, 0, 0, 0]))
        #expect([Byte](Int32(1)) == octets([1, 0, 0, 0]))
        #expect([Byte](UInt64(1)) == octets([1, 0, 0, 0, 0, 0, 0, 0]))
        #expect([Byte](Int64(1)) == octets([1, 0, 0, 0, 0, 0, 0, 0]))
    }

    @Test
    func `A byte collection appends each signed and wide integer`() {
        var output: [Byte] = []
        output.append(Int8(-1))
        output.append(Int16(2))
        output.append(Int32(3))
        output.append(UInt64(4))
        output.append(Int64(5))
        var narrow: [Byte] = []
        narrow.append(UInt16(0x0102))
        narrow.append(UInt32(3))
        #expect(narrow == octets([2, 1, 3, 0, 0, 0]))
        #expect(output == octets([0xFF, 2, 0, 3, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0]))
    }

    #if Byte
        @Test
        func `An unsigned byte array appends each wide integer`() {
            var output: [UInt8] = []
            output.append(Int16(2))
            output.append(Int32(3))
            output.append(UInt64(4))
            output.append(Int64(5))
            output.append(UInt32(6))
            #expect(output == [2, 0, 3, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0])
        }
    #endif

    @Test
    func `An integer writes its bytes into a chosen collection`() {
        let bytes: ContiguousArray<Byte> = UInt16(0x0102).bytes(endianness: .big)
        #expect(Array(bytes) == octets([1, 2]))
    }

    @Test
    func `An integer is read from a byte span of its width only`() {
        let bytes = octets([2, 1])
        #expect(UInt16(bytes.span) == 0x0102)
        #expect(UInt32(bytes.span) == nil)
    }
}
