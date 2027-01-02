import Binary
import Byte
import Testing

enum `RangeReplaceableCollection+Binary Tests` {}

extension `RangeReplaceableCollection+Binary Tests` {
    @Suite
    struct `Range replaceable collections serialize and decode fixed width integers` {

        @Test
        func `Array materializes one integer as bytes`() {
            let bytes = [Byte](UInt32(0x1234_5678), endianness: .big)
            #expect(bytes == [Byte](bitPatterns: [0x12, 0x34, 0x56, 0x78]))
        }

        @Test
        func `ContiguousArray materializes one integer as bytes`() {
            let bytes = ContiguousArray<Byte>(UInt32(0x1234_5678), endianness: .little)
            #expect(Array(bytes) == [Byte](bitPatterns: [0x78, 0x56, 0x34, 0x12]))
        }

        @Test
        func `serialization accepts any Collection of integers`() {
            let values: ArraySlice<UInt16> = [1, 2, 3][...]
            let bytes = ContiguousArray<Byte>(serializing: values, endianness: .big)
            #expect(Array(bytes) == [Byte](bitPatterns: [0, 1, 0, 2, 0, 3]))
        }

        @Test
        func `append writes an integer into any range replaceable byte collection`() {
            var bytes = ContiguousArray([Byte](bitPatterns: [0xFF]))
            bytes.append(UInt16(0x1234), endianness: .little)
            #expect(Array(bytes) == [Byte](bitPatterns: [0xFF, 0x34, 0x12]))
        }

        @Test
        func `appending a sized integer without endianness writes its own width`() {
            var bytes: [Byte] = []
            bytes.append(UInt8(0x01))
            bytes.append(Int8(-1))
            bytes.append(UInt16(0x0302))
            #expect(bytes == [Byte](bitPatterns: [0x01, 0xFF, 0x02, 0x03]))
        }

        @Test
        func `appending a platform width integer names its endianness`() {
            var bytes: [Byte] = []
            bytes.append(Byte(0))
            #expect(bytes == [Byte(0)])
            bytes.append(Int(1), endianness: .big)
            #expect(bytes == [Byte(0)] + [Byte](Int(1), endianness: .big))
            #expect(bytes.last == Byte(bitPattern: 1))
        }

        @Test
        func `Array decodes fixed width integers from bytes`() {
            let bytes = [Byte](bitPatterns: [0x01, 0x00, 0x02, 0x00])
            let values = [UInt16](bytes: bytes, endianness: .little)
            #expect(values == [1, 2])
        }

        @Test
        func `decoding can produce a non Array collection`() {
            let bytes = [Byte](bitPatterns: [0x00, 0x01, 0x00, 0x02])
            let values = ContiguousArray<UInt16>(bytes: bytes, endianness: .big)
            #expect(values.map { $0 } == [1, 2])
        }

        @Test
        func `decoding rejects an incomplete final integer`() {
            let bytes = [Byte](bitPatterns: [0x01, 0x00, 0x02])
            #expect([UInt16](bytes: bytes, endianness: .little) == nil)
        }
    }
}
