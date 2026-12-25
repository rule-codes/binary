#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Byte
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `LEB128 of an UnsignedInteger allocates its array`() {
            Self.record("Array.init(leb128: T) where Element == Byte, T: UnsignedInteger & FixedWidthInteger", expected: 1) {
                Benchmark.consume([Byte](leb128: UInt(1)))
            }
        }

        @Test
        func `LEB128 of a SignedInteger allocates its array`() {
            Self.record("Array.init(leb128: T) where Element == Byte, T: SignedInteger & FixedWidthInteger", expected: 1) {
                Benchmark.consume([Byte](leb128: Int(1)))
            }
        }

        @Test
        func `a Float written into a reserved sink allocates nothing`() {
            var sink: [Byte] = []
            sink.reserveCapacity(64)
            Self.record("Swift::Float.bytes(into:endianness:)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                Float(1.5).bytes(into: &sink)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `UInt16 appended to reserved bytes allocates nothing`() {
            var sink: [UInt8] = []
            sink.reserveCapacity(64)
            Self.record("[UInt8].append(_: UInt16, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(UInt16(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `Int16 appended to reserved bytes allocates nothing`() {
            var sink: [UInt8] = []
            sink.reserveCapacity(64)
            Self.record("[UInt8].append(_: Int16, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(Int16(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `UInt32 appended to reserved bytes allocates nothing`() {
            var sink: [UInt8] = []
            sink.reserveCapacity(64)
            Self.record("[UInt8].append(_: UInt32, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(UInt32(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `Int32 appended to reserved bytes allocates nothing`() {
            var sink: [UInt8] = []
            sink.reserveCapacity(64)
            Self.record("[UInt8].append(_: Int32, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(Int32(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `UInt64 appended to reserved bytes allocates nothing`() {
            var sink: [UInt8] = []
            sink.reserveCapacity(64)
            Self.record("[UInt8].append(_: UInt64, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(UInt64(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `Int64 appended to reserved bytes allocates nothing`() {
            var sink: [UInt8] = []
            sink.reserveCapacity(64)
            Self.record("[UInt8].append(_: Int64, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(Int64(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `bytes made from some FixedWidthInteger allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: some FixedWidthInteger, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](Int(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from Int8 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: Int8, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](Int8(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from UInt16 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: UInt16, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](UInt16(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from Int16 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: Int16, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](Int16(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from UInt32 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: UInt32, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](UInt32(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from Int32 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: Int32, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](Int32(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from UInt64 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: UInt64, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](UInt64(1), endianness: .big))
            }
        }

        @Test
        func `bytes made from Int64 allocate their one collection`() {
            Self.record("RangeReplaceableCollection<Byte>.init(_: Int64, endianness: Binary.Endianness)", expected: 1) {
                Benchmark.consume([Byte](Int64(1), endianness: .big))
            }
        }

        @Test
        func `bytes serializing a collection allocate their one collection`() {
            let values: [UInt32] = [1, 2, 3]
            Self.record("RangeReplaceableCollection<Byte>.init(serializing:endianness:)", expected: 1) {
                Benchmark.consume([Byte](serializing: values, endianness: .big))
            }
        }

        @Test
        func `UInt32 appended to a reserved collection of Byte allocates nothing`() {
            var sink: [Byte] = []
            sink.reserveCapacity(64)
            Self.record("RangeReplaceableCollection<Byte>.append(_: UInt32, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(UInt32(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }

        @Test
        func `Int32 appended to a reserved collection of Byte allocates nothing`() {
            var sink: [Byte] = []
            sink.reserveCapacity(64)
            Self.record("RangeReplaceableCollection<Byte>.append(_: Int32, endianness: Binary.Endianness)", expected: 0) {
                sink.removeAll(keepingCapacity: true)
                sink.append(Int32(1), endianness: .big)
                Benchmark.consume(sink.count)
            }
        }
    }
#endif
