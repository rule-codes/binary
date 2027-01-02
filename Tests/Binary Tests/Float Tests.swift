import Binary
import Byte
import Testing

enum `Float Tests` {}

extension `Float Tests` {
    @Suite
    struct `A Float is its bit pattern in four bytes` {}
}

extension `Float Tests`.`A Float is its bit pattern in four bytes` {
    @Test
    func `One is written as its bit pattern, little-endian by default and big-endian on request`() {
        #expect(Float(1).bytes() == [Byte](bitPatterns: [0x00, 0x00, 0x80, 0x3F]))
        #expect(Float(1).bytes(endianness: .big) == [Byte](bitPatterns: [0x3F, 0x80, 0x00, 0x00]))
    }

    @Test
    func `Negative zero and a NaN are written as they are held`() {
        #expect(Float(-0.0).bytes() == [Byte](bitPatterns: [0x00, 0x00, 0x00, 0x80]))
        #expect(Float(bitPattern: 0x7FC0_0001).bytes() == [Byte](bitPatterns: [0x01, 0x00, 0xC0, 0x7F]))
    }

    @Test
    func `Bytes read back give the same bit pattern`() throws {
        let values: [Float] = [0, -0.0, 1, -1.5, .pi, .infinity, Float(bitPattern: 0x7FC0_0001)]
        for value in values {
            let read = try #require(Float(bytes: value.bytes()))
            #expect(read.bitPattern == value.bitPattern)
        }
    }

    @Test
    func `Any count of bytes but four is no Float`() {
        #expect(Float(bytes: [Byte](bitPatterns: [UInt8](repeating: 0, count: 3))) == nil)
        #expect(Float(bytes: [Byte](bitPatterns: [UInt8](repeating: 0, count: 8))) == nil)
    }
}
