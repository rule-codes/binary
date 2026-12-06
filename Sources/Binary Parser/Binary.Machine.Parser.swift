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
            return Parser(program: builder.build(), root: root.node)
        }

        @inlinable
        public static func recursive<Output>(
            depth: Cardinal? = nil,
            _ build: (inout Builder, Reference<Output>) -> Expression<Output>
        ) -> Parser<Output> {
            var builder = Builder(depth: depth)

            let holeID = builder.allocate(.hole)
            let ref = Reference<Output>(node: holeID)

            let root = build(&builder, ref)

            builder.inner[holeID] = .ref(root.node)

            return Parser(program: builder.build(), root: root.node)
        }
    }

    extension Binary.Machine.Reference {

        @inlinable
        public func expression(
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<Output> {
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .ref(self.node)
            let nodeID = builder.allocate(node)
            return Binary.Machine.Expression(node: nodeID)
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
