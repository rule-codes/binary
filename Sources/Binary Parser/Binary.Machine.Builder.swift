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
            init(depth: Cardinal? = nil) {
                self.inner = Machine::Machine.Builder(depth: depth)
            }
        }

    }

    extension Binary.Machine {

        @available(*, deprecated, renamed: "Machine.Capture.Mode.Unchecked")
        public typealias Mode = Machine::Machine.Capture.Mode.Unchecked
    }

    extension Binary.Machine.Builder {
        @usableFromInline
        mutating func allocate(
            _ node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>
        ) -> Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID {
            inner.allocate(node)
        }

        @usableFromInline
        var captures: Machine::Machine.Capture.Store<Machine::Machine.Capture.Mode.Unchecked> {
            get { inner.captures }
            _modify { yield &inner.captures }
        }

        @usableFromInline
        consuming func build() -> Machine::Machine.Program<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> {
            inner.build()
        }

        @inlinable
        public mutating func embed<Output>(
            _ parser: Binary.Machine.Parser<Output>
        ) -> Binary.Machine.Expression<Output> {
            return Binary.Machine.Expression(node: inner.allocate(.leaf(.embedded(parser.program, root: parser.root))))
        }
    }
#endif
