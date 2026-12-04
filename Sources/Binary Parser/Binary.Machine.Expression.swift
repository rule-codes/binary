#if Parser
    public import Binary
    import Graph
    public import Machine
    import Vector

    extension Binary.Machine {
        public struct Expression<Output> {
            @usableFromInline
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID

            @usableFromInline
            init(node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID) {
                self.node = node
            }
        }
    }
#endif
