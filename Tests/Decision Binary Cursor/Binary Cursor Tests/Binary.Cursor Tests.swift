#if Cursor
    import Difference
    import Binary
    import Byte
    import Span
    import Testing

    @Suite
    struct `Binary.Cursor Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
        @Suite(.serialized) struct Performance {}
    }

    extension `Binary.Cursor Tests`.Unit {

        @Test
        func `init with default indices sets reader and writer to zero`() {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let cursor = Binary.Cursor(storage: bytes.span)

            let readerIndex = cursor[.reader]
            let writerIndex = cursor[.writer]
            let readable = cursor.readable
            let writable = cursor.writable
            #expect(readerIndex == 0)
            #expect(writerIndex == 0)
            #expect(readable == 0)
            #expect(writable == 5)
        }

        @Test
        func `init with custom indices preserves positions`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 1,
                writer: 4
            )

            let readerIndex = cursor[.reader]
            let writerIndex = cursor[.writer]
            let readable = cursor.readable
            let writable = cursor.writable
            #expect(readerIndex == 1)
            #expect(writerIndex == 4)
            #expect(readable == 3)
            #expect(writable == 1)
        }

        @Test
        func `init unchecked preconditions valid bounds`() {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let cursor = Binary.Cursor(

                __unchecked: (),
                storage: bytes.span,
                reader: 1,
                writer: 4
            )

            let readerIndex = cursor[.reader]
            let writerIndex = cursor[.writer]
            #expect(readerIndex == 1)
            #expect(writerIndex == 4)
        }

        @Test
        func `move reader by advances reader by offset`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 5
            )

            try cursor.move(.reader, by: Difference(2))
            let readerIndex = cursor[.reader]
            let readable = cursor.readable
            #expect(readerIndex == 2)
            #expect(readable == 3)
        }

        @Test
        func `move reader by unchecked advances reader`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 5
            )

            cursor.move(__unchecked: (), .reader, by: Difference(2))
            let readerIndex = cursor[.reader]
            #expect(readerIndex == 2)
        }

        @Test
        func `move writer by advances writer by offset`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 2
            )

            try cursor.move(.writer, by: Difference(2))
            let writerIndex = cursor[.writer]
            let writable = cursor.writable
            #expect(writerIndex == 4)
            #expect(writable == 1)
        }

        @Test
        func `move writer by unchecked advances writer`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 2
            )

            cursor.move(__unchecked: (), .writer, by: Difference(2))
            let writerIndex = cursor[.writer]
            #expect(writerIndex == 4)
        }

        @Test
        func `move reader to sets absolute position`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 5
            )

            try cursor.move(.reader, to: 3)
            let readerIndex = cursor[.reader]
            #expect(readerIndex == 3)
        }

        @Test
        func `move reader to unchecked sets absolute position`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 5
            )

            cursor.move(__unchecked: (), .reader, to: 3)
            let readerIndex = cursor[.reader]
            #expect(readerIndex == 3)
        }

        @Test
        func `move writer to sets absolute position`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 2
            )

            try cursor.move(.writer, to: 4)
            let writerIndex = cursor[.writer]
            #expect(writerIndex == 4)
        }

        @Test
        func `move writer to unchecked sets absolute position`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 2
            )

            cursor.move(__unchecked: (), .writer, to: 4)
            let writerIndex = cursor[.writer]
            #expect(writerIndex == 4)
        }

        @Test
        func `reset clears both indices to zero`() throws(Binary.Cursor<Swift::Span<Byte>>.Error) {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 2,
                writer: 4
            )

            cursor.reset()
            let readerIndex = cursor[.reader]
            let writerIndex = cursor[.writer]
            #expect(readerIndex == 0)
            #expect(writerIndex == 0)
        }

        @Test
        func `isReadable returns true when bytes available`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 3
            )

            let isReadable = cursor.isReadable
            #expect(isReadable == true)
        }

        @Test
        func `isReadable returns false when no bytes available`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 3,
                writer: 3
            )

            let isReadable = cursor.isReadable
            #expect(isReadable == false)
        }

        @Test
        func `isWritable returns true when space available`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 1
            )

            let isWritable = cursor.isWritable
            #expect(isWritable == true)
        }

        @Test
        func `isWritable returns false when no space available`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 3
            )

            let isWritable = cursor.isWritable
            #expect(isWritable == false)
        }

        @Test
        func `withUnsafeBytes provides correct slice`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 1,
                writer: 4
            )

            unsafe cursor.withUnsafeBytes { ptr in

                let count = ptr.count
                let byte0 = unsafe ptr[0]
                let byte1 = unsafe ptr[1]
                let byte2 = unsafe ptr[2]
                #expect(count == 3)
                #expect(byte0 == 2)
                #expect(byte1 == 3)
                #expect(byte2 == 4)
            }
        }
    }

    extension `Binary.Cursor Tests`.`Edge Case` {

        @Test
        func `init throws when reader exceeds writer`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]

            do throws(Binary.Cursor<Swift::Span<Byte>>.Error) {
                _ = try Binary.Cursor(
                    storage: bytes.span,
                    reader: 2,
                    writer: 1
                )
                Issue.record("expected Binary.Cursor.Error.invariant")
            } catch {

            }
        }

        @Test
        func `init throws when writer exceeds storage count`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]

            do throws(Binary.Cursor<Swift::Span<Byte>>.Error) {
                _ = try Binary.Cursor(
                    storage: bytes.span,
                    reader: 0,
                    writer: 10
                )
                Issue.record("expected Binary.Cursor.Error.bounds")
            } catch {

            }
        }

        @Test
        func `move reader by throws when exceeding writer`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >
            .Error)
        {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 3
            )

            do throws(Binary.Cursor<Swift::Span<Byte>>.Error) {
                try cursor.move(.reader, by: Difference(5))
                Issue.record("expected Binary.Cursor.Error.invariant")
            } catch {

            }
        }

        @Test
        func `move writer by throws when exceeding storage count`() throws(Binary.Cursor<
            Swift::Span<Byte>
        >.Error) {
            let bytes: [Byte] = [
                Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3), Byte(bitPattern: 4),
                Byte(bitPattern: 5),
            ]
            var cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 3
            )

            do throws(Binary.Cursor<Swift::Span<Byte>>.Error) {
                try cursor.move(.writer, by: Difference(10))
                Issue.record("expected Binary.Cursor.Error.bounds")
            } catch {

            }
        }

        @Test
        func `withUnsafeBytes propagates typed error`() throws(Binary.Cursor<Swift::Span<Byte>>
            .Error)
        {
            enum Fault: Swift::Error { case expected }

            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2), Byte(bitPattern: 3)]
            let cursor = try Binary.Cursor(
                storage: bytes.span,
                reader: 0,
                writer: 3
            )

            do throws(Fault) {
                try unsafe cursor.withUnsafeBytes { (_: UnsafeRawBufferPointer) throws(Fault) in
                    throw Fault.expected
                }
                Issue.record("expected Fault.expected")
            } catch {

            }
        }
    }
#endif
