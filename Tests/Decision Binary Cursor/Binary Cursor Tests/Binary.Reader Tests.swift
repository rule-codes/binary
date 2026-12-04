#if Cursor
    import Difference
    import Binary
    import Byte
    import Span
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
        func `init unchecked preconditions valid bounds`() {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]

            let reader = Binary.Reader(__unchecked: (), storage: bytes.span, index: 2)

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
        func `move reader by unchecked advances reader`() {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var reader = Binary.Reader(storage: bytes.span)

            reader.move(__unchecked: (), by: Difference(3))
            let readerIndex = reader.index
            #expect(readerIndex == 3)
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
        func `move reader to unchecked sets position`() {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var reader = Binary.Reader(storage: bytes.span)

            reader.move(__unchecked: (), to: 4)
            let readerIndex = reader.index
            #expect(readerIndex == 4)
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
#endif
