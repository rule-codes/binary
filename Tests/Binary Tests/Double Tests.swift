import Binary
import Byte
import Testing

enum `Double Tests` {}

extension `Double Tests` {
    @Suite
    struct `A Double is its bit pattern in eight bytes` {}
}

extension `Double Tests`.`A Double is its bit pattern in eight bytes` {
    @Test
    func `One is written as its bit pattern, little-endian by default and big-endian on request`() {
        #expect(1.0.bytes() == [Byte](bitPatterns: [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x3F]))
        #expect(1.0.bytes(endianness: .big) == [Byte](bitPatterns: [0x3F, 0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]))
    }

    @Test
    func `Negative zero and a NaN are written as they are held`() {
        #expect((-0.0).bytes() == [Byte](bitPatterns: [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x80]))
        let nan = Double(bitPattern: 0x7FF8_0000_0000_0001)
        #expect(nan.bytes() == [Byte](bitPatterns: [0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF8, 0x7F]))
    }

    @Test
    func `Bytes read back give the same bit pattern`() throws {
        let values: [Double] = [0, -0.0, 1, -1.5, .pi, .infinity, -.infinity, .greatestFiniteMagnitude, Double(bitPattern: 0x7FF8_0000_0000_0001)]
        for value in values {
            let read = try #require(Double(bytes: value.bytes()))
            #expect(read.bitPattern == value.bitPattern)
            let big = try #require(Double(bytes: value.bytes(endianness: .big), endianness: .big))
            #expect(big.bitPattern == value.bitPattern)
        }
    }

    @Test
    func `Writing into a buffer appends the same bytes`() {
        var buffer: [Byte] = [Byte(bitPattern: 0xAA)]
        1.0.bytes(into: &buffer)
        #expect(buffer == [Byte](bitPatterns: [0xAA, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x3F]))
    }

    @Test
    func `Any count of bytes but eight is no Double`() {
        #expect(Double(bytes: [Byte]()) == nil)
        #expect(Double(bytes: [Byte](bitPatterns: [UInt8](repeating: 0, count: 7))) == nil)
        #expect(Double(bytes: [Byte](bitPatterns: [UInt8](repeating: 0, count: 9))) == nil)
    }
}
