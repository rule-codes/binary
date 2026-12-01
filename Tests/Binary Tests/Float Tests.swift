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
        #expect(Float(1).bytes() == [0x00, 0x00, 0x80, 0x3F].map { Byte(bitPattern: $0) })
        #expect(Float(1).bytes(endianness: .big) == [0x3F, 0x80, 0x00, 0x00].map { Byte(bitPattern: $0) })
    }

    @Test
    func `Negative zero and a NaN are written as they are held`() {
        #expect(Float(-0.0).bytes() == [0x00, 0x00, 0x00, 0x80].map { Byte(bitPattern: $0) })
        #expect(Float(bitPattern: 0x7FC0_0001).bytes() == [0x01, 0x00, 0xC0, 0x7F].map { Byte(bitPattern: $0) })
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
        #expect(Float(bytes: [UInt8](repeating: 0, count: 3).map { Byte(bitPattern: $0) }) == nil)
        #expect(Float(bytes: [UInt8](repeating: 0, count: 8).map { Byte(bitPattern: $0) }) == nil)
    }
}
