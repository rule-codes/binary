#if Cursor
    import Difference
    import Binary
    import Byte
    import Cardinal
    import Ordinal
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

    extension `Binary.Cursor Tests`.`Edge Case` {

        private typealias Refusal = Binary.Cursor<Swift::Span<Byte>>.Error

        private static let bytes = [UInt8](1...5).map(Byte.init(bitPattern:))

        private static let far = Ordinal(UInt.max)

        @Test
        func `each index moves up to its bounds and no further`() throws {
            var cursor = try Binary.Cursor(storage: Self.bytes.span, reader: 1, writer: 3)

            #expect(throws: Refusal.invariant(reader: 4, writer: 3)) { try cursor.move(.reader, by: Difference(3)) }
            #expect(throws: Refusal.invariant(reader: 4, writer: 3)) { try cursor.move(.reader, to: 4) }
            #expect(throws: Refusal.bounds(.reader, value: -1, lower: 0, upper: 3)) {
                try cursor.move(.reader, by: Difference(-2))
            }
            #expect(throws: Refusal.invariant(reader: 1, writer: 0)) { try cursor.move(.writer, by: Difference(-3)) }
            #expect(throws: Refusal.invariant(reader: 1, writer: 0)) { try cursor.move(.writer, to: 0) }
            #expect(throws: Refusal.bounds(.writer, value: 6, lower: 1, upper: 5)) {
                try cursor.move(.writer, by: Difference(3))
            }
            #expect(throws: Refusal.bounds(.writer, value: 6, lower: 1, upper: 5)) { try cursor.move(.writer, to: 6) }

            var (readers, writers): ([Ordinal], [Ordinal]) = ([], [])
            try cursor.move(.reader, by: Difference(-1))
            readers.append(cursor[.reader])
            try cursor.move(.reader, by: Difference(3))
            readers.append(cursor[.reader])
            try cursor.move(.writer, by: Difference(2))
            writers.append(cursor[.writer])
            try cursor.move(.writer, by: Difference(-2))
            writers.append(cursor[.writer])
            try cursor.move(.writer, to: 5)
            try cursor.move(.reader, to: 5)
            readers.append(cursor[.reader])
            try cursor.move(.writer, to: 5)
            writers.append(cursor[.writer])
            #expect(readers == [0, 3, 5])
            #expect(writers == [5, 3, 5])
        }

        @Test
        func `a position or an offset beyond Int is refused`() throws {
            var cursor = try Binary.Cursor(storage: Self.bytes.span, reader: 1, writer: 3)
            let offset = Difference(polarity: .positive, magnitude: .init(Cardinal(UInt.max)))

            #expect(throws: Refusal.overflow(.reader)) { try cursor.move(.reader, to: Self.far) }
            #expect(throws: Refusal.overflow(.writer)) { try cursor.move(.writer, to: Self.far) }
            #expect(throws: Refusal.overflow(.reader)) { try cursor.move(.reader, by: offset) }
            #expect(throws: Refusal.overflow(.writer)) { try cursor.move(.writer, by: offset) }
            #expect(throws: Refusal.overflow(.reader)) { try cursor.move(.reader, by: Difference(exactly: Int.max)) }
            #expect(throws: Refusal.overflow(.writer)) { try cursor.move(.writer, by: Difference(exactly: Int.max)) }
            let (reader, writer) = (cursor[.reader], cursor[.writer])
            #expect(reader == 1)
            #expect(writer == 3)

            #expect(throws: Refusal.overflow(.reader)) {
                _ = try Binary.Cursor(storage: Self.bytes.span, reader: Self.far, writer: 3).count
            }
            #expect(throws: Refusal.overflow(.writer)) {
                _ = try Binary.Cursor(storage: Self.bytes.span, reader: 1, writer: Self.far).count
            }
        }

        @Test
        func `the bytes of a cursor are those between its indices, none once the storage lost them`() throws {
            let storage = Shrinking(Self.bytes)
            let cursor = try Binary.Cursor(storage: storage, reader: 1, writer: 5)
            let (count, first) = (cursor.bytes.count, cursor.bytes[0])
            #expect(count == 4)
            #expect(first == Byte(bitPattern: 2))
            storage.shrink()
            let none = cursor.bytes.isEmpty
            #expect(none)
        }
    }
#endif
