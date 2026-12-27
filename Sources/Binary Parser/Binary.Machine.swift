#if Parser
    public import Binary
    public import Byte
    import Cardinal
    public import Cursor
    public import Index
    public import Machine
    import Ordinal
    import Parser
    import Tagged

    extension Binary {

        public enum Machine {}
    }

    extension Binary.Machine {

        typealias Node = Machine::Machine.Node<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>

        typealias Value = Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>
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

    extension Binary.Machine {

        @inlinable
        public static func take1(
            in builder: inout Builder
        ) -> Expression<Byte> {
            builder.expression(.leaf(.take1))
        }

        @inlinable
        public static func take(
            _ n: Index<Byte>.Count,
            in builder: inout Builder
        ) -> Expression<[Byte]> {
            builder.expression(.leaf(.take(n)))
        }

        @inlinable
        public static func skip(
            _ n: Index<Byte>.Count,
            in builder: inout Builder
        ) -> Expression<Void> {
            builder.expression(.leaf(.skip(n)))
        }

        @inlinable
        public static func byte(
            _ expected: Byte,
            in builder: inout Builder
        ) -> Expression<Byte> {
            builder.expression(.leaf(.byte(expected)))
        }

        @inlinable
        public static func bytes(
            _ expected: [Byte],
            in builder: inout Builder
        ) -> Expression<[Byte]> {
            builder.expression(.leaf(.bytes(expected)))
        }

        @inlinable
        public static func end(
            in builder: inout Builder
        ) -> Expression<Void> {
            builder.expression(.leaf(.end))
        }

        @inlinable
        public static func u8(
            in builder: inout Builder
        ) -> Expression<UInt8> {
            builder.expression(.leaf(.u8))
        }

        @inlinable
        public static func u16le(
            in builder: inout Builder
        ) -> Expression<UInt16> {
            builder.expression(.leaf(.u16le))
        }

        @inlinable
        public static func u16be(
            in builder: inout Builder
        ) -> Expression<UInt16> {
            builder.expression(.leaf(.u16be))
        }

        @inlinable
        public static func u32le(
            in builder: inout Builder
        ) -> Expression<UInt32> {
            builder.expression(.leaf(.u32le))
        }

        @inlinable
        public static func u32be(
            in builder: inout Builder
        ) -> Expression<UInt32> {
            builder.expression(.leaf(.u32be))
        }

        @inlinable
        public static func u64le(
            in builder: inout Builder
        ) -> Expression<UInt64> {
            builder.expression(.leaf(.u64le))
        }

        @inlinable
        public static func u64be(
            in builder: inout Builder
        ) -> Expression<UInt64> {
            builder.expression(.leaf(.u64be))
        }

        @inlinable
        public static func i8(
            in builder: inout Builder
        ) -> Expression<Int8> {
            builder.expression(.leaf(.i8))
        }

        @inlinable
        public static func i16le(
            in builder: inout Builder
        ) -> Expression<Int16> {
            builder.expression(.leaf(.i16le))
        }

        @inlinable
        public static func i16be(
            in builder: inout Builder
        ) -> Expression<Int16> {
            builder.expression(.leaf(.i16be))
        }

        @inlinable
        public static func i32le(
            in builder: inout Builder
        ) -> Expression<Int32> {
            builder.expression(.leaf(.i32le))
        }

        @inlinable
        public static func i32be(
            in builder: inout Builder
        ) -> Expression<Int32> {
            builder.expression(.leaf(.i32be))
        }

        @inlinable
        public static func i64le(
            in builder: inout Builder
        ) -> Expression<Int64> {
            builder.expression(.leaf(.i64le))
        }

        @inlinable
        public static func i64be(
            in builder: inout Builder
        ) -> Expression<Int64> {
            builder.expression(.leaf(.i64be))
        }

        @inlinable
        public static func uleb128(
            in builder: inout Builder
        ) -> Expression<UInt64> {
            builder.expression(.leaf(.uleb128))
        }

        @inlinable
        public static func sleb128(
            in builder: inout Builder
        ) -> Expression<Int64> {
            builder.expression(.leaf(.sleb128))
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func pure<Output>(
            _ value: Output,
            in builder: inout Builder
        ) -> Expression<Output> {
            builder.expression(.pure(.make(value)))
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func sequence<A, B, C>(
            _ a: Expression<A>,
            _ b: Expression<B>,
            combine: @escaping (A, B) -> C,
            in builder: inout Builder
        ) -> Expression<C> {
            let captureID = builder.inner.captures.insert(combine)
            return builder.expression(
                .sequence(
                    a: builder.node(of: a),
                    b: builder.node(of: b),
                    combine: .init(capture: captureID)
                )
            )
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func choice<Output>(
            _ first: Expression<Output>,
            _ rest: Expression<Output>...,
            in builder: inout Builder
        ) -> Expression<Output> {
            var alternatives: [Machine::Machine.Node<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>.ID] = []
            alternatives.reserveCapacity(rest.count + 1)
            alternatives.append(builder.node(of: first))
            for expression in rest { alternatives.append(builder.node(of: expression)) }
            return builder.expression(.oneOf(alternatives))
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func many<T>(
            _ expr: Expression<T>,
            in builder: inout Builder
        ) -> Expression<[T]> {
            return builder.expression(
                .many(
                    child: builder.node(of: expr),
                    finalize: .init(elementType: T.self, store: &builder.inner.captures)
                )
            )
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func fold<T, Acc>(
            _ expr: Expression<T>,
            initial: Acc,
            combine: @escaping (Acc, T) -> Acc,
            in builder: inout Builder
        ) -> Expression<Acc> {
            let captureID = builder.inner.captures.insert(combine)
            return builder.expression(
                .fold(
                    child: builder.node(of: expr),
                    initial: .make(initial),
                    combine: .init(capture: captureID)
                )
            )
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func optional<T>(
            _ expr: Expression<T>,
            in builder: inout Builder
        ) -> Expression<T?> {
            let wrapSome: (T) -> T? = { Swift::Optional.some($0) }
            let captureID = builder.inner.captures.insert(wrapSome)
            return builder.expression(
                .optional(
                    child: builder.node(of: expr),
                    wrapSome: .init(capture: captureID),
                    noneValue: .make(T?.none)
                )
            )
        }
    }

    extension Binary.Machine {

        @usableFromInline
        static func run<Input: Cursor.`Protocol` & Swift::Collection, Output>(
            program: Machine::Machine.Program<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>,
            root: Machine::Machine.Node<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>.ID,
            input: inout Input,
            as outputType: Output.Type
        ) throws(Fault) -> Output where Input.Element == Byte, Input.Failure == Never {
            try Run<Input>.fitting(try value(of: root, in: program, from: &input)[as: Output.self])
        }

        @specialized(where Input == ArraySlice<Byte>)
        private static func value<Input: Cursor.`Protocol` & Swift::Collection>(
            of root: Machine::Machine.Node<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>.ID,
            in program: Machine::Machine.Program<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>,
            from input: inout Input
        ) throws(Fault) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>
        where Input.Element == Byte, Input.Failure == Never {
            var run = Run<Input>(program: program)
            return try run.value(of: root, from: &input)
        }
    }
#endif
