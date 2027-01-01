#if Cursor
    import Difference
    import Binary
    import Byte
    import Cardinal
    import Ordinal
    import Span
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Binary.Reader Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
        @Suite(.serialized) struct Performance {}
    }

    extension `Binary.Reader Tests`.Unit {

        @Test
        func `init with default index sets reader to zero`() {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let reader = Binary.Reader(storage: bytes.span)

            let readerIndex = reader.index
            let remaining = reader.remaining
            #expect(readerIndex == 0)
            #expect(remaining == 5)
        }

        @Test
        func `a reader spans its storage and shows the first byte until it ends`() throws(Binary.Reader<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [Byte(bitPattern: 7), Byte(bitPattern: 8)]
            var reader = Binary.Reader(storage: bytes.span)

            let start = reader.start
            let end = reader.end
            let first = reader.first
            #expect(start == 0)
            #expect(end == 2)
            #expect(first == Byte(bitPattern: 7))
            _ = try reader.byte()
            _ = try reader.byte()
            let past = reader.first
            #expect(past == nil)
        }

        @Test
        func `init with custom index preserves position`() throws(Binary.Reader<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let reader = try Binary.Reader(storage: bytes.span, index: 2)

            let readerIndex = reader.index
            let remaining = reader.remaining
            #expect(readerIndex == 2)
            #expect(remaining == 3)
        }

        @Test
        func `move reader by advances reader by offset`() throws(Binary.Reader<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var reader = Binary.Reader(storage: bytes.span)

            try reader.move(by: Difference(3))
            let readerIndex = reader.index
            let remaining = reader.remaining
            #expect(readerIndex == 3)
            #expect(remaining == 2)
        }

        @Test
        func `move reader by allows negative offset for rewind`() throws(Binary.Reader<
            Swift::Span<Byte>
        >.Error) {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var reader = try Binary.Reader(storage: bytes.span, index: 3)

            try reader.move(by: Difference(-2))
            let readerIndex = reader.index
            let remaining = reader.remaining
            #expect(readerIndex == 1)
            #expect(remaining == 4)
        }

        @Test
        func `move reader to sets absolute position`() throws(Binary.Reader<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var reader = Binary.Reader(storage: bytes.span)

            try reader.move(to: 4)
            let readerIndex = reader.index
            let remaining = reader.remaining
            #expect(readerIndex == 4)
            #expect(remaining == 1)
        }

        @Test
        func `reset clears reader index to zero`() throws(Binary.Reader<Swift::Span<Byte>>.Error) {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var reader = try Binary.Reader(storage: bytes.span, index: 3)

            reader.reset()
            let readerIndex = reader.index
            let remaining = reader.remaining
            #expect(readerIndex == 0)
            #expect(remaining == 5)
        }

        @Test
        func `hasRemaining returns true when bytes available`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let reader = Binary.Reader(storage: bytes.span)

            let hasRemaining = reader.hasRemaining
            #expect(hasRemaining == true)
        }

        @Test
        func `hasRemaining returns false at end`() throws(Binary.Reader<Swift::Span<Byte>>.Error) {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let reader = try Binary.Reader(storage: bytes.span, index: 3)

            let hasRemaining = reader.hasRemaining
            #expect(hasRemaining == false)
        }

        @Test
        func `isAtEnd returns true at end`() throws(Binary.Reader<Swift::Span<Byte>>.Error) {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let reader = try Binary.Reader(storage: bytes.span, index: 3)

            let isAtEnd = reader.isAtEnd
            #expect(isAtEnd == true)
        }

        @Test
        func `isAtEnd returns false when bytes remain`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let reader = Binary.Reader(storage: bytes.span)

            let isAtEnd = reader.isAtEnd
            #expect(isAtEnd == false)
        }

        @Test
        func `withUnsafeBytes provides correct slice`() throws(Binary.Reader<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let reader = try Binary.Reader(storage: bytes.span, index: 2)

            unsafe reader.withUnsafeBytes { ptr in

                let count = ptr.count
                let byte0 = unsafe ptr[0]
                let byte1 = unsafe ptr[1]
                let byte2 = unsafe ptr[2]
                #expect(count == 3)
                #expect(byte0 == 3)
                #expect(byte1 == 4)
                #expect(byte2 == 5)
            }
        }

        @Test
        func `withUnsafeBytes returns empty for exhausted reader`() throws(Binary.Reader<
            Swift::Span<Byte>
        >.Error) {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let reader = try Binary.Reader(storage: bytes.span, index: 3)

            unsafe reader.withUnsafeBytes { ptr in

                let count = ptr.count
                #expect(count == 0)
            }
        }

        @Test
        func `storage property provides access to underlying data`() {
            let bytes: [Byte] = [Byte(bitPattern: 10), Byte(bitPattern: 20), Byte(bitPattern: 30)]
            let reader = Binary.Reader(storage: bytes.span)

            let storageCount = reader.storage.count
            let firstByte = reader.storage[0]
            #expect(storageCount == 3)
            #expect(firstByte == Byte(bitPattern: 10))
        }
    }

    extension `Binary.Reader Tests`.`Edge Case` {

        @Test
        func `move reader by throws on out of bounds`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            var reader = Binary.Reader(storage: bytes.span)

            do throws(Binary.Reader<Swift::Span<Byte>>.Error) {
                try reader.move(by: Difference(10))
                Issue.record("expected Binary.Reader.Error.bounds")
            } catch {

            }
        }

        @Test
        func `move reader to throws on out of bounds`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            var reader = Binary.Reader(storage: bytes.span)

            do throws(Binary.Reader<Swift::Span<Byte>>.Error) {
                try reader.move(to: 10)
                Issue.record("expected Binary.Reader.Error.bounds")
            } catch {

            }
        }

        @Test
        func `withUnsafeBytes propagates typed error`() {
            enum Fault: Swift::Error { case expected }

            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let reader = Binary.Reader(storage: bytes.span)

            do throws(Fault) {
                try unsafe reader.withUnsafeBytes { (_: UnsafeRawBufferPointer) throws(Fault) in
                    throw Fault.expected
                }
                Issue.record("expected Fault.expected")
            } catch {

            }
        }
    }

    extension `Binary.Reader Tests`.`Edge Case` {

        @Test
        func `a piece reads no byte past its end and no byte before its start`() throws {
            let bytes: [Byte] = [1, 2, 3, 4, 5].map { Byte(bitPattern: $0) }
            var reader = Binary.Reader(storage: bytes.span)
            _ = try reader.byte()
            var piece = try reader.split(2)

            let rest = try reader.byte().bitPattern
            #expect(rest == 4)

            let count = piece.count
            #expect(count == 2)
            let first = try piece.byte().bitPattern
            #expect(first == 2)
            #expect(throws: Binary.Reader<Swift::Span<Byte>>.Error.bounds(value: 4, lower: 1, upper: 3)) {
                _ = try piece.integer(UInt16.self, endianness: .big)
            }
            #expect(throws: Binary.Reader<Swift::Span<Byte>>.Error.self) {
                try piece.move(to: 0)
            }
            let index = piece.index
            #expect(index == 2)
            piece.reset()
            let again = piece.index
            #expect(again == 1)
        }

        @Test
        func `a split past the end is refused and leaves the reader where it was`() {
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            var reader = Binary.Reader(storage: bytes.span)
            #expect(throws: Binary.Reader<Swift::Span<Byte>>.Error.bounds(value: 2, lower: 0, upper: 1)) {
                _ = try reader.split(2)
            }
            let index = reader.index
            #expect(index == 0)
        }

        @Test
        func `a size the type cannot hold is refused`() {
            let bytes: [Byte] = [1, 2, 3].map { Byte(bitPattern: $0) }
            var reader = Binary.Reader(storage: bytes.span)
            #expect(throws: Binary.Reader<Swift::Span<Byte>>.Error.width(byteCount: 3, bitWidth: 16)) {
                _ = try reader.integer(UInt16.self, byteCount: 3, endianness: .big)
            }
            #expect(throws: Binary.Reader<Swift::Span<Byte>>.Error.width(byteCount: 0, bitWidth: 16)) {
                _ = try reader.integer(UInt16.self, byteCount: 0, endianness: .big)
            }
        }
    }

    extension `Binary.Reader Tests`.Unit {

        @Test
        func `integers are read in the stated size and byte order`() throws {
            let bytes: [Byte] = [0x01, 0x02, 0x03, 0x01, 0x02, 0x03, 0xFF, 0xFE]
                .map { Byte(bitPattern: $0) }
            var reader = Binary.Reader(storage: bytes.span)
            let big = try reader.integer(UInt32.self, byteCount: 3, endianness: .big)
            #expect(big == 0x010203)
            let little = try reader.integer(UInt32.self, byteCount: 3, endianness: .little)
            #expect(little == 0x030201)
            let negative = try reader.integer(Int16.self, endianness: .big)
            #expect(negative == -2)
        }

        @Test
        func `a signed integer of fewer bytes keeps its sign`() throws {
            let bytes: [Byte] = [Byte(bitPattern: 0xFF), Byte(bitPattern: 0x80)]
            var reader = Binary.Reader(storage: bytes.span)
            let value = try reader.integer(Int64.self, byteCount: 1, endianness: .little)
            #expect(value == -1)
            let other = try reader.integer(Int32.self, byteCount: 1, endianness: .big)
            #expect(other == -128)
        }

        @Test
        func `a reader over stated bounds reads between them alone`() throws {
            let bytes: [Byte] = [1, 2, 3, 4, 5].map { Byte(bitPattern: $0) }
            var reader = try Binary.Reader(storage: bytes.span, start: 1, end: 3)
            let count = reader.count
            #expect(count == 2)
            let value = try reader.integer(UInt16.self, endianness: .big)
            #expect(value == 0x0203)
            let ended = reader.isAtEnd
            #expect(ended)
        }

        @Test
        func `bounds outside the storage or reversed are refused`() {
            let bytes: [Byte] = [1, 2, 3].map { Byte(bitPattern: $0) }
            #expect(throws: (any Swift.Error).self) {
                _ = try Binary.Reader(storage: bytes.span, start: 0, end: 4).count
            }
            #expect(throws: (any Swift.Error).self) {
                _ = try Binary.Reader(storage: bytes.span, start: 2, end: 1).count
            }
        }

        #if LEB128
            @Test(.hang)
            func `a generic integer type reads LEB128 by its signedness`() throws {
                func read<Integer: Swift::FixedWidthInteger>(
                    _: Integer.Type,
                    _ bytes: [Byte]
                ) throws -> Integer {
                    var reader = Binary.Reader(storage: bytes.span)
                    return try reader.leb128(Integer.self)
                }
                let bytes = [Byte(bitPattern: 0x7F)]
                #expect(try read(Int8.self, bytes) == -1)
                #expect(try read(UInt8.self, bytes) == 127)
            }
        #endif

        #if LEB128
            @Test
            func `LEB128 numbers are read, and a cut one is refused without moving`() throws {
                let bytes: [Byte] = [0xE5, 0x8E, 0x26, 0x7F, 0x80].map { Byte(bitPattern: $0) }
                var reader = Binary.Reader(storage: bytes.span)
                let unsigned = try reader.leb128(UInt32.self)
                #expect(unsigned == 624485)
                let signed = try reader.leb128(Int32.self)
                #expect(signed == -1)
                #expect(throws: Binary.LEB128.Error.unterminated) {
                    _ = try reader.leb128(UInt32.self)
                }
                let index = reader.index
                #expect(index == 4)
            }
        #endif
    }

    extension `Binary.Reader Tests`.`Edge Case` {

        private typealias Refusal = Binary.Reader<Swift::Span<Byte>>.Error

        private static let bytes = [UInt8](1...5).map(Byte.init(bitPattern:))

        private static let far = Ordinal(UInt.max)

        @Test
        func `finish moves a reader to its end, past the bytes that are left`() throws {
            var reader = try Binary.Reader(storage: Self.bytes.span, start: 1, end: 4)
            reader.finish()
            let (index, ended, none, first) = (reader.index, reader.isAtEnd, reader.bytes.isEmpty, reader.first)
            #expect(index == 4)
            #expect(ended)
            #expect(none)
            #expect(first == nil)
        }

        @Test
        func `a reader moves up to its bounds and no further`() throws {
            var reader = try Binary.Reader(storage: Self.bytes.span, start: 1, end: 4)

            #expect(throws: Refusal.bounds(value: 0, lower: 1, upper: 4)) { try reader.move(by: Difference(-1)) }
            #expect(throws: Refusal.bounds(value: 5, lower: 1, upper: 4)) { try reader.move(by: Difference(4)) }
            #expect(throws: Refusal.bounds(value: 0, lower: 1, upper: 4)) { try reader.move(to: 0) }
            #expect(throws: Refusal.bounds(value: 5, lower: 1, upper: 4)) { try reader.move(to: 5) }

            var positions: [Ordinal] = []
            try reader.move(by: Difference(3))
            positions.append(reader.index)
            try reader.move(by: Difference(-3))
            positions.append(reader.index)
            try reader.move(to: 4)
            positions.append(reader.index)
            try reader.move(to: 1)
            positions.append(reader.index)
            #expect(positions == [4, 1, 4, 1])
        }

        @Test
        func `a reader starts at any position up to its end`() throws {
            let whole = try Binary.Reader(storage: Self.bytes.span, index: 5).isAtEnd
            let empty = try Binary.Reader(storage: Self.bytes.span, start: 5, end: 5).isAtEnd
            #expect(whole)
            #expect(empty)
            #expect(throws: Refusal.bounds(value: 6, lower: 0, upper: 5)) {
                _ = try Binary.Reader(storage: Self.bytes.span, index: 6).count
            }
        }

        @Test
        func `a position, an offset or a size beyond Int is refused`() throws {
            var reader = try Binary.Reader(storage: Self.bytes.span, index: 1)
            let offset = Difference(polarity: .positive, magnitude: .init(Cardinal(UInt.max)))

            #expect(throws: Refusal.overflow) { try reader.move(to: Self.far) }
            #expect(throws: Refusal.overflow) { try reader.move(by: offset) }
            #expect(throws: Refusal.overflow) { try reader.move(by: Difference(exactly: Int.max)) }
            #expect(throws: Refusal.overflow) { _ = try reader.split(Cardinal(UInt.max)).count }
            #expect(throws: Refusal.overflow) { _ = try reader.split(Cardinal(UInt(Int.max))).count }
            #expect(throws: Refusal.width(byteCount: .max, bitWidth: 16)) {
                _ = try reader.integer(UInt16.self, byteCount: Cardinal(UInt.max), endianness: .big)
            }
            let index = reader.index
            #expect(index == 1)

            #expect(throws: Refusal.overflow) { _ = try Binary.Reader(storage: Self.bytes.span, index: Self.far).count }
            #expect(throws: Refusal.overflow) {
                _ = try Binary.Reader(storage: Self.bytes.span, start: 0, end: Self.far).count
            }
        }

        @Test
        func `a storage that lost its bytes gives none and refuses a read`() throws {
            let storage = Shrinking(Self.bytes)
            var reader = try Binary.Reader(storage: storage, index: 1)
            storage.shrink()

            let (none, first) = (reader.bytes.isEmpty, reader.first)
            #expect(none)
            #expect(first == nil)
            #expect(throws: Refusal.bounds(value: 2, lower: 0, upper: 5)) { _ = try reader.byte() }
            #expect(throws: Refusal.bounds(value: 3, lower: 0, upper: 5)) {
                _ = try reader.integer(UInt16.self, endianness: .big)
            }
            #if LEB128
                #expect(throws: Binary.LEB128.Error.unterminated) { _ = try reader.leb128(UInt32.self) }
            #endif
            let index = reader.index
            #expect(index == 1)
        }
    }
#endif
