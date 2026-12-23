#if Parser
    public import Binary

    extension Binary.Parse {

        public struct Converting<Source, Target>
        where Source: FixedWidthInteger, Target: FixedWidthInteger {

            public let endianness: Binary.Endianness

            @inlinable
            public init(endianness: Binary.Endianness) {
                self.endianness = endianness
            }
        }
    }

    extension Binary.Parse.Converting: Parsing {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = Target

        public typealias Failure = Binary.Parse.Converting<Source, Target>.Error

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> Target {
            let sourceSize = MemoryLayout<Source>.size
            guard input.count >= sourceSize else {
                throw .endOfInput(expected: "\(sourceSize) bytes for \(Source.self)")
            }

            let base = input.startIndex
            var sourceValue: Source = 0

            switch endianness {
            case .little:
                for i in (0..<sourceSize) {
                    let term = Source(truncatingIfNeeded: input[base + i].bitPattern) << (i * 8)
                    sourceValue |= term
                }

            case .big:
                for i in (0..<sourceSize) {
                    let term =
                        Source(truncatingIfNeeded: input[base + i].bitPattern)
                        << ((sourceSize - 1 - i) * 8)
                    sourceValue |= term
                }
            }

            input.removeFirst(sourceSize)

            guard let targetValue = Target(exactly: sourceValue) else {
                throw .overflow(source: sourceValue)
            }

            return targetValue
        }
    }

    extension Binary.Parse.Converting: Swift.Sendable where Source: Swift.Sendable, Target: Swift.Sendable {}
    extension Binary.Parse.Converting: Swift.Equatable where Source: Swift.Equatable, Target: Swift.Equatable {}
    extension Binary.Parse.Converting: Swift.Hashable where Source: Swift.Hashable, Target: Swift.Hashable {}
#endif
