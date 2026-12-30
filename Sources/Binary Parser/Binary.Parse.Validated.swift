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
            guard let rawValue = T.RawValue(consuming: &input, endianness: endianness) else {
                throw .endOfInput(expected: "\(MemoryLayout<T.RawValue>.size) bytes for \(T.RawValue.self)")
            }

            guard let result = T(rawValue: rawValue) else {
                throw .invalid(rawValue: rawValue)
            }

            return result
        }
    }

    extension Binary.Parse.Validated: Swift.Sendable where T: Swift.Sendable {}
    extension Binary.Parse.Validated: Swift.Equatable where T: Swift.Equatable {}
    extension Binary.Parse.Validated: Swift.Hashable where T: Swift.Hashable {}
#endif
