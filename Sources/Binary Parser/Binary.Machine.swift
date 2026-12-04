#if Parser
    public import Binary
    import Index
    public import Machine
    import Tagged

    extension Binary {

        public enum Machine {}
    }

    extension Binary.Machine {

        public typealias Frame<Position> = Machine::Machine.Frame<
            Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID, Position, Machine::Machine.Capture.Mode.Unchecked, Fault, Never
        >
    }

    extension Binary.Machine.Parser where Output == UInt8 {

        @inlinable
        public static var u8: Self {
            Binary.Machine.build { Binary.Machine.u8(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<UInt8>.u8")
        @inlinable
        public static func u8Parser() -> Parser<UInt8> {
            Parser<UInt8>.u8
        }
    }

    extension Binary.Machine.Parser where Output == UInt16 {

        @inlinable
        public static var u16le: Self {
            Binary.Machine.build { Binary.Machine.u16le(in: &$0) }
        }

        @inlinable
        public static var u16be: Self {
            Binary.Machine.build { Binary.Machine.u16be(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<UInt16>.u16le")
        @inlinable
        public static func u16leParser() -> Parser<UInt16> {
            Parser<UInt16>.u16le
        }

        @available(*, deprecated, message: "rewrite: Parser<UInt16>.u16be")
        @inlinable
        public static func u16beParser() -> Parser<UInt16> {
            Parser<UInt16>.u16be
        }
    }

    extension Binary.Machine.Parser where Output == UInt32 {

        @inlinable
        public static var u32le: Self {
            Binary.Machine.build { Binary.Machine.u32le(in: &$0) }
        }

        @inlinable
        public static var u32be: Self {
            Binary.Machine.build { Binary.Machine.u32be(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<UInt32>.u32le")
        @inlinable
        public static func u32leParser() -> Parser<UInt32> {
            Parser<UInt32>.u32le
        }

        @available(*, deprecated, message: "rewrite: Parser<UInt32>.u32be")
        @inlinable
        public static func u32beParser() -> Parser<UInt32> {
            Parser<UInt32>.u32be
        }
    }

    extension Binary.Machine.Parser where Output == UInt64 {

        @inlinable
        public static var u64le: Self {
            Binary.Machine.build { Binary.Machine.u64le(in: &$0) }
        }

        @inlinable
        public static var u64be: Self {
            Binary.Machine.build { Binary.Machine.u64be(in: &$0) }
        }

        @inlinable
        public static var uleb128: Self {
            Binary.Machine.build { Binary.Machine.uleb128(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<UInt64>.u64le")
        @inlinable
        public static func u64leParser() -> Parser<UInt64> {
            Parser<UInt64>.u64le
        }

        @available(*, deprecated, message: "rewrite: Parser<UInt64>.u64be")
        @inlinable
        public static func u64beParser() -> Parser<UInt64> {
            Parser<UInt64>.u64be
        }

        @available(*, deprecated, message: "rewrite: Parser<UInt64>.uleb128")
        @inlinable
        public static func uleb128Parser() -> Parser<UInt64> {
            Parser<UInt64>.uleb128
        }
    }

    extension Binary.Machine.Parser where Output == Int8 {

        @inlinable
        public static var i8: Self {
            Binary.Machine.build { Binary.Machine.i8(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<Int8>.i8")
        @inlinable
        public static func i8Parser() -> Parser<Int8> {
            Parser<Int8>.i8
        }
    }

    extension Binary.Machine.Parser where Output == Int16 {

        @inlinable
        public static var i16le: Self {
            Binary.Machine.build { Binary.Machine.i16le(in: &$0) }
        }

        @inlinable
        public static var i16be: Self {
            Binary.Machine.build { Binary.Machine.i16be(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<Int16>.i16le")
        @inlinable
        public static func i16leParser() -> Parser<Int16> {
            Parser<Int16>.i16le
        }

        @available(*, deprecated, message: "rewrite: Parser<Int16>.i16be")
        @inlinable
        public static func i16beParser() -> Parser<Int16> {
            Parser<Int16>.i16be
        }
    }

    extension Binary.Machine.Parser where Output == Int32 {

        @inlinable
        public static var i32le: Self {
            Binary.Machine.build { Binary.Machine.i32le(in: &$0) }
        }

        @inlinable
        public static var i32be: Self {
            Binary.Machine.build { Binary.Machine.i32be(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<Int32>.i32le")
        @inlinable
        public static func i32leParser() -> Parser<Int32> {
            Parser<Int32>.i32le
        }

        @available(*, deprecated, message: "rewrite: Parser<Int32>.i32be")
        @inlinable
        public static func i32beParser() -> Parser<Int32> {
            Parser<Int32>.i32be
        }
    }

    extension Binary.Machine.Parser where Output == Int64 {

        @inlinable
        public static var i64le: Self {
            Binary.Machine.build { Binary.Machine.i64le(in: &$0) }
        }

        @inlinable
        public static var i64be: Self {
            Binary.Machine.build { Binary.Machine.i64be(in: &$0) }
        }

        @inlinable
        public static var sleb128: Self {
            Binary.Machine.build { Binary.Machine.sleb128(in: &$0) }
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, message: "rewrite: Parser<Int64>.i64le")
        @inlinable
        public static func i64leParser() -> Parser<Int64> {
            Parser<Int64>.i64le
        }

        @available(*, deprecated, message: "rewrite: Parser<Int64>.i64be")
        @inlinable
        public static func i64beParser() -> Parser<Int64> {
            Parser<Int64>.i64be
        }

        @available(*, deprecated, message: "rewrite: Parser<Int64>.sleb128")
        @inlinable
        public static func sleb128Parser() -> Parser<Int64> {
            Parser<Int64>.sleb128
        }
    }

    extension Binary.Machine {

        @available(*, deprecated, renamed: "Machine.Transform")
        public typealias Transform = Machine::Machine.Transform

        @available(*, deprecated, renamed: "Machine.Combine")
        public typealias Combine = Machine::Machine.Combine

        @available(*, deprecated, renamed: "Machine.Finalize")
        public typealias Finalize = Machine::Machine.Finalize

        @available(*, deprecated, renamed: "Machine.Next")
        public typealias Next = Machine::Machine.Next
    }
#endif
