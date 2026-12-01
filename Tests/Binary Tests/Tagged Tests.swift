import Binary
import Byte
import Tagged
import Testing

enum `Tagged Tests` {
    enum Metres {}
}

extension `Tagged Tests` {
    @Suite
    struct `A tagged Double is its underlying Double's bytes` {}
}

extension `Tagged Tests`.`A tagged Double is its underlying Double's bytes` {
    @Test
    func `A tagged Double is written as its Double and read back as one`() throws {
        let length = Tagged<`Tagged Tests`.Metres, Double>(_unchecked: 1)
        #expect(length.bytes() == [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x3F].map { Byte(bitPattern: $0) })
        var buffer: [Byte] = []
        length.bytes(into: &buffer)
        #expect(buffer == 1.0.bytes())
        let read = try #require(Tagged<`Tagged Tests`.Metres, Double>(bytes: buffer))
        #expect(read.underlying == 1)
        #expect(Tagged<`Tagged Tests`.Metres, Double>(bytes: [Byte(bitPattern: 0)]) == nil)
    }
}
