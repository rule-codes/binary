import Binary
import Byte
import Testing

enum `Int32 Tests` {}

extension `Int32 Tests` {
    @Suite
    struct `Int32 byte encoding preserves values and endianness` {
    }
}

extension `Int32 Tests`.`Int32 byte encoding preserves values and endianness` {
    @Suite struct `Int32 values round trip across byte orders and numeric boundaries` {}

    @Suite struct `No Int32 byte encoding boundary cases are defined` {}

    @Suite struct `No Int32 byte encoding integration cases are defined` {}

    @Suite(.serialized) struct `No Int32 byte encoding performance cases are defined` {}
}

extension `Int32 Tests`.`Int32 byte encoding preserves values and endianness`
    .`Int32 values round trip across byte orders and numeric boundaries`
{

    @Test
    func `Integer encoding writes bytes in little endian order`() {
        let value: Int32 = 0x1234_5678
        let bytes = value.bytes(endianness: .little)
        #expect(bytes == [0x78, 0x56, 0x34, 0x12].map { Byte(bitPattern: $0) })
    }

    @Test
    func `Integer encoding writes bytes in big endian order`() {
        let value: Int32 = 0x1234_5678
        let bytes = value.bytes(endianness: .big)
        #expect(bytes == [0x12, 0x34, 0x56, 0x78].map { Byte(bitPattern: $0) })
    }

    @Test
    func `Integer encoding represents zero with bytes that are all zero`() {
        let value: Int32 = 0
        #expect(
            value.bytes(endianness: .little)
                == [0x00, 0x00, 0x00, 0x00].map { Byte(bitPattern: $0) }
        )
        #expect(
            value.bytes(endianness: .big) == [0x00, 0x00, 0x00, 0x00].map { Byte(bitPattern: $0) }
        )
    }

    @Test
    func `Integer encoding preserves the maximum positive value`() {
        let value: Int32 = .max
        #expect(
            value.bytes(endianness: .little)
                == [0xFF, 0xFF, 0xFF, 0x7F].map { Byte(bitPattern: $0) }
        )
        #expect(
            value.bytes(endianness: .big) == [0x7F, 0xFF, 0xFF, 0xFF].map { Byte(bitPattern: $0) }
        )
    }

    @Test
    func `Integer encoding preserves negative values`() {
        let value: Int32 = -1
        #expect(
            value.bytes(endianness: .little)
                == [0xFF, 0xFF, 0xFF, 0xFF].map { Byte(bitPattern: $0) }
        )
        #expect(
            value.bytes(endianness: .big) == [0xFF, 0xFF, 0xFF, 0xFF].map { Byte(bitPattern: $0) }
        )
    }

    @Test
    func `Integer encoding preserves the minimum negative value`() {
        let value: Int32 = .min
        #expect(
            value.bytes(endianness: .little)
                == [0x00, 0x00, 0x00, 0x80].map { Byte(bitPattern: $0) }
        )
        #expect(
            value.bytes(endianness: .big) == [0x80, 0x00, 0x00, 0x00].map { Byte(bitPattern: $0) }
        )
    }

    @Test
    func `Little endian encoding and decoding recover the original integer`() {

        let original: Int32 = 0x1234_5678
        let bytes = original.bytes(endianness: .little)
        let recovered = Int32(bytes: bytes, endianness: .little)
        #expect(recovered == original)
    }

    @Test
    func `Big endian encoding and decoding recover the original integer`() {

        let original: Int32 = -0x1234_5678
        let bytes = original.bytes(endianness: .big)
        let recovered = Int32(bytes: bytes, endianness: .big)
        #expect(recovered == original)
    }

    @Test
    func `Byte conversion round trips a range of integer values`() {
        let values: [Int32] = [.min, -1_000_000, -1, 0, 1, 1_000_000, .max]

        for original in values {
            let bytesLE = original.bytes(endianness: .little)
            let recoveredLE = Int32(bytes: bytesLE, endianness: .little)
            #expect(recoveredLE == original)

            let bytesBE = original.bytes(endianness: .big)
            let recoveredBE = Int32(bytes: bytesBE, endianness: .big)
            #expect(recoveredBE == original)
        }
    }

    @Test
    func `byte count matches memory layout`() {
        let value: Int32 = 0x1234_5678
        let bytes = value.bytes(endianness: .little)
        #expect(bytes.count == MemoryLayout<Int32>.size)
        #expect(bytes.count == 4)
    }
}

#if Byte
    extension `Int32 Tests` {
        @Suite
        struct `Int32 - Byte encoding Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension `Int32 Tests`.`Int32 - Byte encoding Tests`.Unit {

        @Test
        func `encode to bytes little-endian`() {
            let value: Int32 = 0x1234_5678
            let bytes = value.bytes(endianness: .little)
            #expect(
                bytes == [
                    Byte(bitPattern: 0x78), Byte(bitPattern: 0x56), Byte(bitPattern: 0x34),
                    Byte(bitPattern: 0x12),
                ]
            )
        }

        @Test
        func `encode to bytes big-endian`() {
            let value: Int32 = 0x1234_5678
            let bytes = value.bytes(endianness: .big)
            #expect(
                bytes == [
                    Byte(bitPattern: 0x12), Byte(bitPattern: 0x34), Byte(bitPattern: 0x56),
                    Byte(bitPattern: 0x78),
                ]
            )
        }

        @Test
        func `encode zero`() {
            let value: Int32 = 0
            #expect(
                value.bytes(endianness: .little) == [
                    Byte(bitPattern: 0x00), Byte(bitPattern: 0x00), Byte(bitPattern: 0x00),
                    Byte(bitPattern: 0x00),
                ]
            )
            #expect(
                value.bytes(endianness: .big) == [
                    Byte(bitPattern: 0x00), Byte(bitPattern: 0x00), Byte(bitPattern: 0x00),
                    Byte(bitPattern: 0x00),
                ]
            )
        }

        @Test
        func `encode positive max value`() {
            let value: Int32 = .max
            #expect(
                value.bytes(endianness: .little) == [
                    Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF),
                    Byte(bitPattern: 0x7F),
                ]
            )
            #expect(
                value.bytes(endianness: .big) == [
                    Byte(bitPattern: 0x7F), Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF),
                    Byte(bitPattern: 0xFF),
                ]
            )
        }

        @Test
        func `encode negative value`() {
            let value: Int32 = -1
            #expect(
                value.bytes(endianness: .little) == [
                    Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF),
                    Byte(bitPattern: 0xFF),
                ]
            )
            #expect(
                value.bytes(endianness: .big) == [
                    Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF), Byte(bitPattern: 0xFF),
                    Byte(bitPattern: 0xFF),
                ]
            )
        }

        @Test
        func `encode negative min value`() {
            let value: Int32 = .min
            #expect(
                value.bytes(endianness: .little) == [
                    Byte(bitPattern: 0x00), Byte(bitPattern: 0x00), Byte(bitPattern: 0x00),
                    Byte(bitPattern: 0x80),
                ]
            )
            #expect(
                value.bytes(endianness: .big) == [
                    Byte(bitPattern: 0x80), Byte(bitPattern: 0x00), Byte(bitPattern: 0x00),
                    Byte(bitPattern: 0x00),
                ]
            )
        }

        @Test
        func `encode-decode isomorphism little-endian`() {

            let original: Int32 = 0x1234_5678
            let bytes = original.bytes(endianness: .little)
            let recovered = Int32(bytes: bytes, endianness: .little)
            #expect(recovered == original)
        }

        @Test
        func `encode-decode isomorphism big-endian`() {

            let original: Int32 = -0x1234_5678
            let bytes = original.bytes(endianness: .big)
            let recovered = Int32(bytes: bytes, endianness: .big)
            #expect(recovered == original)
        }

        @Test
        func `round-trip multiple values`() {
            let values: [Int32] = [.min, -1_000_000, -1, 0, 1, 1_000_000, .max]

            for original in values {
                let bytesLE = original.bytes(endianness: .little)
                let recoveredLE = Int32(bytes: bytesLE, endianness: .little)
                #expect(recoveredLE == original)

                let bytesBE = original.bytes(endianness: .big)
                let recoveredBE = Int32(bytes: bytesBE, endianness: .big)
                #expect(recoveredBE == original)
            }
        }

        @Test
        func `byte count matches memory layout`() {
            let value: Int32 = 0x1234_5678
            let bytes = value.bytes(endianness: .little)
            #expect(bytes.count == MemoryLayout<Int32>.size)
            #expect(bytes.count == 4)
        }
    }
#endif
