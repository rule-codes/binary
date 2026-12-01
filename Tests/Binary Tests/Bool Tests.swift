import Binary
import Byte
import Testing

enum `Bool Tests` {}

extension `Bool Tests` {
    @Suite
    struct `A truth value is one byte, 1 for true` {}
}

extension `Bool Tests`.`A truth value is one byte, 1 for true` {
    @Test
    func `True is 1 and false is 0`() {
        #expect(true.bytes() == [Byte(bitPattern: 1)])
        #expect(false.bytes() == [Byte(bitPattern: 0)])
        var buffer: [Byte] = []
        true.bytes(into: &buffer)
        false.bytes(into: &buffer)
        #expect(buffer == [Byte(bitPattern: 1), Byte(bitPattern: 0)])
    }

    @Test
    func `Only one byte of 0 or 1 reads back`() {
        #expect(Bool(bytes: [Byte(bitPattern: 1)]) == true)
        #expect(Bool(bytes: [Byte(bitPattern: 0)]) == false)
        #expect(Bool(bytes: [Byte(bitPattern: 2)]) == nil)
        #expect(Bool(bytes: [Byte(bitPattern: 0xFF)]) == nil)
        #expect(Bool(bytes: [Byte]()) == nil)
        #expect(Bool(bytes: [Byte(bitPattern: 1), Byte(bitPattern: 0)]) == nil)
    }
}
