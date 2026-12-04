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

    extension Binary.Machine.Parser where Output == Int8 {

        @inlinable
        public static var i8: Self {
            Binary.Machine.build { Binary.Machine.i8(in: &$0) }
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
#endif
