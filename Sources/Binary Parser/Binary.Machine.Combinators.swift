#if Parser
    public import Binary
    public import Byte
    public import Index
    public import Machine

    extension Binary.Machine {

        @inlinable
        public static func take1(
            in builder: inout Builder
        ) -> Expression<Byte> {
            let nodeID = builder.allocate(.leaf(.take1))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func take(
            _ n: Index<Byte>.Count,
            in builder: inout Builder
        ) -> Expression<[Byte]> {
            let nodeID = builder.allocate(.leaf(.take(Int(bitPattern: n))))
            return Expression(node: nodeID)
        }

        @available(*, deprecated, message: "rewrite: take(Index<Byte>.Count(Cardinal(UInt($0))), in: $1)")
        @_disfavoredOverload
        @inlinable
        public static func take(
            _ n: Int,
            in builder: inout Builder
        ) -> Expression<[Byte]> {
            take(Index<Byte>.Count(Cardinal(UInt(n))), in: &builder)
        }

        @inlinable
        public static func skip(
            _ n: Index<Byte>.Count,
            in builder: inout Builder
        ) -> Expression<Void> {
            let nodeID = builder.allocate(.leaf(.skip(Int(bitPattern: n))))
            return Expression(node: nodeID)
        }

        @available(*, deprecated, message: "rewrite: skip(Index<Byte>.Count(Cardinal(UInt($0))), in: $1)")
        @_disfavoredOverload
        @inlinable
        public static func skip(
            _ n: Int,
            in builder: inout Builder
        ) -> Expression<Void> {
            skip(Index<Byte>.Count(Cardinal(UInt(n))), in: &builder)
        }

        @inlinable
        public static func byte(
            _ expected: Byte,
            in builder: inout Builder
        ) -> Expression<Byte> {
            let nodeID = builder.allocate(.leaf(.byte(expected)))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func bytes(
            _ expected: [Byte],
            in builder: inout Builder
        ) -> Expression<[Byte]> {
            let nodeID = builder.allocate(.leaf(.bytes(expected)))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func end(
            in builder: inout Builder
        ) -> Expression<Void> {
            let nodeID = builder.allocate(.leaf(.end))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u8(
            in builder: inout Builder
        ) -> Expression<UInt8> {
            let nodeID = builder.allocate(.leaf(.u8))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u16le(
            in builder: inout Builder
        ) -> Expression<UInt16> {
            let nodeID = builder.allocate(.leaf(.u16le))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u16be(
            in builder: inout Builder
        ) -> Expression<UInt16> {
            let nodeID = builder.allocate(.leaf(.u16be))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u32le(
            in builder: inout Builder
        ) -> Expression<UInt32> {
            let nodeID = builder.allocate(.leaf(.u32le))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u32be(
            in builder: inout Builder
        ) -> Expression<UInt32> {
            let nodeID = builder.allocate(.leaf(.u32be))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u64le(
            in builder: inout Builder
        ) -> Expression<UInt64> {
            let nodeID = builder.allocate(.leaf(.u64le))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func u64be(
            in builder: inout Builder
        ) -> Expression<UInt64> {
            let nodeID = builder.allocate(.leaf(.u64be))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i8(
            in builder: inout Builder
        ) -> Expression<Int8> {
            let nodeID = builder.allocate(.leaf(.i8))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i16le(
            in builder: inout Builder
        ) -> Expression<Int16> {
            let nodeID = builder.allocate(.leaf(.i16le))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i16be(
            in builder: inout Builder
        ) -> Expression<Int16> {
            let nodeID = builder.allocate(.leaf(.i16be))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i32le(
            in builder: inout Builder
        ) -> Expression<Int32> {
            let nodeID = builder.allocate(.leaf(.i32le))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i32be(
            in builder: inout Builder
        ) -> Expression<Int32> {
            let nodeID = builder.allocate(.leaf(.i32be))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i64le(
            in builder: inout Builder
        ) -> Expression<Int64> {
            let nodeID = builder.allocate(.leaf(.i64le))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func i64be(
            in builder: inout Builder
        ) -> Expression<Int64> {
            let nodeID = builder.allocate(.leaf(.i64be))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func uleb128(
            in builder: inout Builder
        ) -> Expression<UInt64> {
            let nodeID = builder.allocate(.leaf(.uleb128))
            return Expression(node: nodeID)
        }

        @inlinable
        public static func sleb128(
            in builder: inout Builder
        ) -> Expression<Int64> {
            let nodeID = builder.allocate(.leaf(.sleb128))
            return Expression(node: nodeID)
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func pure<Output>(
            _ value: Output,
            in builder: inout Builder
        ) -> Expression<Output> {
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .pure(.make(value))
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
        }
    }

    extension Binary.Machine.Expression {

        @inlinable
        public func map<T>(
            _ transform: @escaping (Output) -> T,
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<T> {
            let captureID = builder.captures.insert(transform)
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .map(
                child: self.node,
                transform: .init(capture: captureID)
            )
            let nodeID = builder.allocate(node)
            return Binary.Machine.Expression(node: nodeID)
        }

        @inlinable
        public func map<T>(
            _ transform: @escaping (Output) throws(Binary.Machine.Fault) -> T,
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<T> {
            let captureID = builder.captures.insert(transform)
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .tryMap(
                child: self.node,
                transform: .init(capture: captureID)
            )
            let nodeID = builder.allocate(node)
            return Binary.Machine.Expression(node: nodeID)
        }

        @available(*, deprecated, renamed: "map(_:in:)")
        @inlinable
        public func tryMap<T>(
            _ transform: @escaping (Output) throws(Binary.Machine.Fault) -> T,
            in builder: inout Binary.Machine.Builder
        ) -> Binary.Machine.Expression<T> {
            map(transform, in: &builder)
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
            let captureID = builder.captures.insert(combine)
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .sequence(
                a: a.node,
                b: b.node,
                combine: .init(capture: captureID)
            )
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func choice<Output>(
            _ first: Expression<Output>,
            _ rest: Expression<Output>...,
            in builder: inout Builder
        ) -> Expression<Output> {
            let nodeIDs = [first.node] + rest.map { $0.node }
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .oneOf(nodeIDs)
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
        }

        @available(*, deprecated, renamed: "choice(_:_:in:)")
        @inlinable
        public static func oneOf<Output>(
            _ first: Expression<Output>,
            _ rest: Expression<Output>...,
            in builder: inout Builder
        ) -> Expression<Output> {
            let nodeIDs = [first.node] + rest.map { $0.node }
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .oneOf(nodeIDs)
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func many<T>(
            _ expr: Expression<T>,
            in builder: inout Builder
        ) -> Expression<[T]> {
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .many(
                child: expr.node,
                finalize: .init(elementType: T.self, store: &builder.captures)
            )
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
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
            let captureID = builder.captures.insert(combine)
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .fold(
                child: expr.node,
                initial: .make(initial),
                combine: .init(capture: captureID)
            )
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
        }
    }

    extension Binary.Machine {

        @inlinable
        public static func optional<T>(
            _ expr: Expression<T>,
            in builder: inout Builder
        ) -> Expression<T?> {
            let wrapSome: (T) -> T? = { Swift::Optional.some($0) }
            let captureID = builder.captures.insert(wrapSome)
            let node: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked> = .optional(
                child: expr.node,
                wrapSome: .init(capture: captureID),
                noneValue: .make(T?.none)
            )
            let nodeID = builder.allocate(node)
            return Expression(node: nodeID)
        }
    }
#endif
