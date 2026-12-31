#if Parser
    public import Binary

    extension Binary.Parse {

        public struct Inline<let Count: Int, Element: FixedWidthInteger> {

            public let endianness: Binary.Endianness

            @inlinable
            public init(endianness: Binary.Endianness) {
                self.endianness = endianness
            }
        }
    }

    extension Binary.Parse.Inline: Parsing {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = InlineArray<Count, Element>

        public typealias Failure = Parser::Parser.First.Error

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> Output {
            try Output(parsing: &input, endianness: endianness)
        }
    }

    extension Binary.Parse.Inline: Swift.Sendable where Element: Swift.Sendable {}
    extension Binary.Parse.Inline: Swift.Equatable where Element: Swift.Equatable {}
    extension Binary.Parse.Inline: Swift.Hashable where Element: Swift.Hashable {}
#endif
