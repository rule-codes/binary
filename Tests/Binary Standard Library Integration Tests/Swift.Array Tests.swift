#if Byte
    import Binary
    import Binary_Standard_Library_Integration
    import Testing

    @Suite
    struct `Array Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `Array<UInt16>.init?<C: Collection>(bytes: [UInt8], endianness:)`() {
            let bytes: [UInt8] = [0x01, 0x00, 0x02, 0x00]
            let values = [UInt16](bytes: bytes, endianness: .little)
            #expect(values == [1, 2])
        }

        @Test
        func `Array<UInt16>.init?<C: Collection>(bytes: [UInt8]) returns nil on odd count`() {
            let odd: [UInt8] = [0x01, 0x00, 0x02]
            #expect([UInt16](bytes: odd, endianness: .little) == nil)
        }
    }
#endif
