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
            let bytes = input.prefix(count)
            guard bytes.count == Int(clamping: count) else {
                throw .unexpected(expected: "\(Int(clamping: count)) bytes for variable-width integer")
            }
            input = input.dropFirst(count)
            return value(of: bytes)
        }

        @inlinable
        internal func value(of bytes: ArraySlice<Byte>) -> T {
            let span = bytes.span
            let size = span.count
            var value: T = 0
            for position in 0..<size {
                let index = endianness == .little ? size - 1 - position : position
                value = value << 8 | T(truncatingIfNeeded: span[index].bitPattern)
            }
            let unused = T.bitWidth &- size &* 8
            return (value << unused) >> unused
        }
    }

    extension Binary.Parse.Variable: Swift.Sendable where T: Swift.Sendable {}
    extension Binary.Parse.Variable: Swift.Equatable where T: Swift.Equatable {}
    extension Binary.Parse.Variable: Swift.Hashable where T: Swift.Hashable {}
#endif
