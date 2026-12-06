#if Parser
    public import Binary

    extension Binary.Parse {

        public struct Validated<T>
        where T: RawRepresentable, T.RawValue: FixedWidthInteger {

            public let endianness: Binary.Endianness

            @inlinable
            public init(endianness: Binary.Endianness) {
                self.endianness = endianness
            }
        }
    }

    extension Binary.Parse.Validated: Parsing {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = T

        public typealias Failure = Binary.Parse.Validated<T>.Error

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> T {
            let rawSize = MemoryLayout<T.RawValue>.size
            guard input.count >= rawSize else {
                throw .endOfInput(expected: "\(rawSize) bytes for \(T.RawValue.self)")
            }

            let base = input.startIndex
            var rawValue: T.RawValue = 0

            switch endianness {
            case .little:
                for i in (0..<rawSize) {
                    let term = T.RawValue(truncatingIfNeeded: input[base + i].bitPattern) << (i * 8)
                    rawValue |= term
                }

            case .big:
                for i in (0..<rawSize) {
                    let term =
                        T.RawValue(truncatingIfNeeded: input[base + i].bitPattern)
                        << ((rawSize - 1 - i) * 8)
                    rawValue |= term
                }
            }

            input.removeFirst(rawSize)

            guard let result = T(rawValue: rawValue) else {
                throw .invalid(rawValue: rawValue)
            }

            return result
        }
    }
#endif
