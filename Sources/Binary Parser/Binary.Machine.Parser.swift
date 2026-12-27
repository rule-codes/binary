#if Parser
    public import Binary
    public import Cardinal
    public import Machine
    public import Byte
    public import Cursor
    internal import Index
    import Ordinal
    import Parser

    extension Binary.Machine {

        public struct Parser<Output> {

            public let program: Machine::Machine.Program<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>

            public let root: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID

            @usableFromInline
            init(
                program: Machine::Machine.Program<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>,
                root: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID
            ) {
                self.program = program
                self.root = root
            }
        }

        @inlinable
        public static func build<Output>(
            _ build: (inout Builder) -> Expression<Output>
        ) -> Parser<Output> {
            var builder = Builder()
            let root = build(&builder)
            return builder.parser(root: root)
        }

        @inlinable
        public static func recursive<Output>(
            depth: Cardinal? = nil,
            _ build: (inout Builder, Reference<Output>) -> Expression<Output>
        ) -> Parser<Output> {
            var builder = Builder(depth: depth)

            let reference = Reference<Output>(node: builder.allocate(.hole), origin: builder.origin)

            let root = build(&builder, reference)

            let target = builder.node(of: root)
            let hole = builder.node(of: reference)
            builder.inner[unchecked: hole] = .ref(target)

            return builder.parser(root: root)
        }
    }

    extension Binary.Machine.Reference {

        @inlinable
        public func expression(
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<Output> {
            builder.expression(.ref(builder.node(of: self)))
        }
    }

    extension Binary.Machine.Parser {

        @inlinable
        public func parse<Input: Cursor.`Protocol` & Swift::Collection>(
            _ input: inout Input
        ) throws(Binary.Machine.Fault) -> Output
        where Input.Element == Byte, Input.Failure == Never {
            try Binary.Machine.run(program: program, root: root, input: &input, as: Output.self)
        }
    }
#endif
