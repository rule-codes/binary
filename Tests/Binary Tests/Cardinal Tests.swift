import Binary
import Byte
import Cardinal
import Testing

enum `Cardinal Tests` {}

extension `Cardinal Tests` {
    @Suite
    struct `A cardinal is its value in eight bytes` {}
}

extension `Cardinal Tests`.`A cardinal is its value in eight bytes` {
    @Test
    func `A cardinal is written as a UInt64, little-endian by default`() {
        #expect(Cardinal(0x0102).bytes() == [0x02, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00].map { Byte(bitPattern: $0) })
        #expect(Cardinal(0x0102).bytes(endianness: .big) == [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x02].map { Byte(bitPattern: $0) })
        #expect(Cardinal.zero.bytes() == [Byte](repeating: Byte(bitPattern: 0), count: 8))
    }

    @Test
    func `Bytes read back give the same cardinal`() throws {
        for value in [Cardinal.zero, Cardinal.one, Cardinal(0xFFFF_FFFF), Cardinal(UInt(Int.max))] {
            let read = try #require(Cardinal(bytes: value.bytes()))
            #expect(read == value)
        }
    }

    @Test
    func `Any count of bytes but eight is no cardinal`() {
        #expect(Cardinal(bytes: [UInt8](repeating: 0, count: 4).map { Byte(bitPattern: $0) }) == nil)
        #expect(Cardinal(bytes: [Byte]()) == nil)
    }
}
