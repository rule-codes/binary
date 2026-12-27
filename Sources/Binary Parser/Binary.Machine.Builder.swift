#if Parser
    public import Binary
    import Cardinal
    import Graph
    public import Machine
    import Vector

    extension Binary.Machine {

        public struct Builder: ~Copyable {
            @usableFromInline
            var inner: Machine::Machine.Builder<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>

            @usableFromInline
            let origin: Origin

            @usableFromInline
            init(depth: Cardinal? = nil) {
                self.inner = Machine::Machine.Builder(depth: depth)
                self.origin = Origin()
            }
        }

    }

    extension Binary.Machine.Builder {
        @usableFromInline
        mutating func allocate(
            _ node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>
        ) -> Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID {
            inner.allocate(node)
        }

        @usableFromInline
        mutating func expression<Output>(
            _ node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>
        ) -> Binary.Machine.Expression<Output> {
            Binary.Machine.Expression(node: allocate(node), origin: origin)
        }

        @usableFromInline
        mutating func node<Output>(
            of expression: Binary.Machine.Expression<Output>
        ) -> Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID {
            expression.origin == origin ? expression.node : allocate(.hole)
        }

        @usableFromInline
        mutating func node<Output>(
            of reference: Binary.Machine.Reference<Output>
        ) -> Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID {
            reference.origin == origin ? reference.node : allocate(.hole)
        }

        @usableFromInline
        consuming func parser<Output>(
            root: Binary.Machine.Expression<Output>
        ) -> Binary.Machine.Parser<Output> {
            let node = node(of: root)
            return Binary.Machine.Parser(program: inner.build(), root: node)
        }

        @inlinable
        public mutating func embed<Output>(
            _ parser: Binary.Machine.Parser<Output>
        ) -> Binary.Machine.Expression<Output> {
            expression(.leaf(.embedded(parser.program, root: parser.root)))
        }
    }
#endif
