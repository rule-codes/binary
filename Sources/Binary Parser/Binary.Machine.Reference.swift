#if Parser
    public import Binary
    import Graph
    public import Machine
    import Vector

    extension Binary.Machine {
        public struct Reference<Output> {
            @usableFromInline
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID

            @usableFromInline
            let origin: Origin

            @usableFromInline
            init(node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID, origin: Origin) {
                self.node = node
                self.origin = origin
            }
        }
    }

    extension Binary.Machine.Reference: Swift.Sendable where Output: Swift.Sendable {}
    extension Binary.Machine.Reference: Swift.Equatable where Output: Swift.Equatable {}
    extension Binary.Machine.Reference: Swift.Hashable where Output: Swift.Hashable {}
#endif
