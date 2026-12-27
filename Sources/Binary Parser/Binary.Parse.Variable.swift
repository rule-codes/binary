#if Parser
    public import Binary
    public import Byte
    public import Index

    extension Binary.Parse {

        public struct Variable<T: FixedWidthInteger> {

            public let count: Index<Byte>.Count

            public let endianness: Binary.Endianness

            @inlinable
            public init?(count: Index<Byte>.Count, endianness: Binary.Endianness) {
                let width = Int(clamping: count)
                guard width > 0, width <= MemoryLayout<T>.size else { return nil }
                self.count = count
                self.endianness = endianness
            }
        }
    }

    extension Binary.Parse.Variable: Parsing {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = T

        public typealias Failure = Parser::Parser.First.Error

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> T {
            let width = Int(clamping: count)
            guard let value = T(consuming: &input, width: width) else {
                throw .unexpected(expected: "\(width) bytes for variable-width integer")
            }
            let unused = T.bitWidth &- width &* 8
            return (endianness == .little ? value.byteSwapped : value << unused) >> unused
        }
    }

    extension Binary.Parse.Variable: Swift.Sendable where T: Swift.Sendable {}
    extension Binary.Parse.Variable: Swift.Equatable where T: Swift.Equatable {}
    extension Binary.Parse.Variable: Swift.Hashable where T: Swift.Hashable {}
#endif
