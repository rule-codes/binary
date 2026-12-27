#if Parser
    public import Binary

    extension InlineArray where Element: FixedWidthInteger {

        @inlinable
        public init(
            parsing input: inout ArraySlice<Byte>,
            endianness: Binary.Endianness
        ) throws(Parser::Parser.First.Error) {
            self = Self(repeating: 0)

            for i in indices {
                guard let value = Element(consuming: &input, endianness: endianness) else {
                    throw .unexpected(expected: "\(MemoryLayout<Element>.size) bytes for \(Element.self)")
                }
                self[i] = value
            }
        }
    }
#endif
