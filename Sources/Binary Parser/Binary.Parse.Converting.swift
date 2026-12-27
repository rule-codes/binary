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
            guard let sourceValue = Source(consuming: &input, endianness: endianness) else {
                throw .endOfInput(expected: "\(MemoryLayout<Source>.size) bytes for \(Source.self)")
            }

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
