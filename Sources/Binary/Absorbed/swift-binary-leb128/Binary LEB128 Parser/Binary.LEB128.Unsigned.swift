#if LEB128
    extension Binary.LEB128 {

        public struct Unsigned<T: UnsignedInteger & FixedWidthInteger>: Sendable {

            @inlinable
            public init() {}
        }
    }

    extension Binary.LEB128.Unsigned: Parsing {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = T

        public typealias Failure = Binary.LEB128.Error

        public typealias Body = Never

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> T {
            var result: T = 0
            var shift: Int = 0
            while let byte = input.popFirst() {
                if try Binary.LEB128.Decode.unsigned(
                    byte: byte.bitPattern,
                    into: &result,
                    shift: &shift
                ) {
                    return result
                }
            }
            throw .unterminated
        }
    }

    extension Binary.LEB128.Unsigned: Swift.Equatable where T: Swift.Equatable {}
    extension Binary.LEB128.Unsigned: Swift.Hashable where T: Swift.Hashable {}
#endif
