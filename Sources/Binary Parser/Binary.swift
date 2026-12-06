#if Parser
    public import Binary
    public import Byte

    extension Binary {

        @inlinable
        public static func parse<T, E: Swift::Error>(
            _ bytes: [Byte],
            _ body: (inout ArraySlice<Byte>) throws(E) -> T
        ) throws(E) -> T {
            var input = bytes[...]
            return try body(&input)
        }

        @inlinable
        public static func parse<Bytes, T, E: Swift::Error>(
            _ bytes: Bytes,
            _ body: (inout ArraySlice<Byte>) throws(E) -> T
        ) throws(E) -> T where Bytes: Swift::Collection, Bytes.Element == Byte {
            var input = Array(bytes)[...]
            return try body(&input)
        }

        @inlinable
        public static func parse<T, E: Swift::Error>(
            _ string: some StringProtocol,
            _ body: (inout ArraySlice<Byte>) throws(E) -> T
        ) throws(E) -> T {
            var input = [Byte](utf8: String(string))[...]
            return try body(&input)
        }
    }
#endif
