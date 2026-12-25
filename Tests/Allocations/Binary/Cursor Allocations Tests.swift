#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Byte
    import Cardinal
    import Ordinal
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `a cursor at two positions allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.init(storage:reader:writer:)", expected: 0) {
                do {
                    let cursor = try Binary.Cursor(storage: bytes.span, reader: 1, writer: 2)
                    Benchmark.consume(cursor.count)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `the count of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.count", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(cursor.count)
            }
        }

        @Test
        func `the readable of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.readable", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(cursor.readable)
            }
        }

        @Test
        func `the writable of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.writable", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(cursor.writable)
            }
        }

        @Test
        func `the isReadable of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.isReadable", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(cursor.isReadable)
            }
        }

        @Test
        func `the isWritable of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.isWritable", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(cursor.isWritable)
            }
        }

        @Test
        func `the bytes of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.bytes", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(cursor.bytes.count)
            }
        }

        @Test
        func `a cursor reset allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.reset()", expected: 0) {
                var cursor = Binary.Cursor(storage: bytes.span)
                cursor.reset()
                Benchmark.consume(cursor.count)
            }
        }

        @Test
        func `the buffer pointer of a cursor allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Cursor.withUnsafeBytes(_:)", expected: 0) {
                let cursor = Binary.Cursor(storage: bytes.span)
                Benchmark.consume(unsafe cursor.withUnsafeBytes { buffer in buffer.count })
            }
        }

        @Test
        func `a reader at an index allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.init(storage:index:)", expected: 0) {
                do {
                    let reader = try Binary.Reader(storage: bytes.span, index: 1)
                    Benchmark.consume(reader.count)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `the index of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.index", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.index)
            }
        }

        @Test
        func `the start of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.start", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.start)
            }
        }

        @Test
        func `the end of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.end", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.end)
            }
        }

        @Test
        func `the count of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.count", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.count)
            }
        }

        @Test
        func `the remaining of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.remaining", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.remaining)
            }
        }

        @Test
        func `the hasRemaining of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.hasRemaining", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.hasRemaining)
            }
        }

        @Test
        func `the isAtEnd of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.isAtEnd", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.isAtEnd)
            }
        }

        @Test
        func `the first of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.first", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.first)
            }
        }

        @Test
        func `the bytes of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.bytes", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(reader.bytes.count)
            }
        }

        @Test
        func `moving a reader by an offset allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.move(by:)", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    try reader.move(by: 1)
                    Benchmark.consume(reader.index)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `moving a reader by an unchecked offset allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.move(__unchecked:by:)", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                reader.move(__unchecked: (), by: 1)
                Benchmark.consume(reader.index)
            }
        }

        @Test
        func `moving a reader to a position allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.move(to:)", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    try reader.move(to: 1)
                    Benchmark.consume(reader.index)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `moving a reader to an unchecked position allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.move(__unchecked:to:)", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                reader.move(__unchecked: (), to: 1)
                Benchmark.consume(reader.index)
            }
        }

        @Test
        func `a reader reset allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.reset()", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                reader.reset()
                Benchmark.consume(reader.index)
            }
        }

        @Test
        func `the buffer pointer of a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.withUnsafeBytes(_:)", expected: 0) {
                let reader = Binary.Reader(storage: bytes.span)
                Benchmark.consume(unsafe reader.withUnsafeBytes { buffer in buffer.count })
            }
        }

        @Test
        func `reading a byte allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.byte()", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    Benchmark.consume(try reader.byte())
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `splitting a reader allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.split(_:)", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    let piece = try reader.split(2)
                    Benchmark.consume(piece.count)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `reading an integer allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.integer(_:byteCount:endianness:)", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    Benchmark.consume(try reader.integer(UInt32.self, endianness: .big))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `reading an unsigned LEB128 allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.leb128(_: Integer.Type) where Integer: UnsignedInteger & FixedWidthInteger", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    Benchmark.consume(try reader.leb128(UInt64.self))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `reading a signed LEB128 allocates nothing`() {
            let bytes: [Byte] = [UInt8]([1, 2, 3, 4]).map(Byte.init(bitPattern:))
            Self.record("Binary.Reader.leb128(_: Integer.Type) where Integer: SignedInteger & FixedWidthInteger", expected: 0) {
                var reader = Binary.Reader(storage: bytes.span)
                do {
                    Benchmark.consume(try reader.leb128(Int64.self))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }
    }
#endif
