#if (os(macOS) || os(Linux)) && !DEBUG
    import Binary
    import Binary_Parser
    import Byte
    import Benchmark
    import Testing

    private enum Marker: UInt8 {
        case zero
    }

    extension Allocations {
        @Test
        func `the parser of a raw value allocates its program`() {
            Self.record("RawRepresentable.parser", expected: 1) {
                Benchmark.consume(Marker.parser)
            }
        }

        @Test
        func `parsing an array from a source copies its bytes`() {
            let bytes: [Byte] = [UInt8]([1, 2]).map(Byte.init(bitPattern:))
            Self.record("Swift.Array.parse(from:)", expected: 1) {
                var source = bytes
                do {
                    Benchmark.consume(try [Byte].parse(from: &source))
                } catch {
                    Benchmark.consume(0)
                }
            }
        }
    }
#endif
