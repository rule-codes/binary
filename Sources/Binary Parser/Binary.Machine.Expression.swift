#if Parser
    public import Binary
    import Graph
    public import Machine
    import Vector
    import Byte
    import Index

    extension Binary.Machine {
        public struct Expression<Output> {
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

    extension Binary.Machine.Expression {

        @inlinable
        public func map<T>(
            _ transform: @escaping (Output) -> T,
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<T> {
            let captureID = builder.inner.captures.insert(transform)
            return builder.expression(
                .map(
                    child: builder.node(of: self),
                    transform: .init(capture: captureID)
                )
            )
        }

        @inlinable
        public func map<T>(
            _ transform: @escaping (Output) throws(Binary.Machine.Fault) -> T,
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<T> {
            let captureID = builder.inner.captures.insert(transform)
            return builder.expression(
                .tryMap(
                    child: builder.node(of: self),
                    transform: .init(capture: captureID)
                )
            )
        }
    }

    extension Binary.Machine.Expression: Swift.Sendable where Output: Swift.Sendable {}
    extension Binary.Machine.Expression: Swift.Equatable where Output: Swift.Equatable {}
    extension Binary.Machine.Expression: Swift.Hashable where Output: Swift.Hashable {}
#endif
