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

        @inlinable
        public static func skip(
            _ n: Index<Byte>.Count,
            in builder: inout Builder
        ) -> Expression<Void> {
            let nodeID = builder.allocate(.leaf(.skip(Int(bitPattern: n))))
            return Expression(node: nodeID)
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

    @inline(__always)
    private func advanceProvenInBounds<Input: Cursor.`Protocol` & Swift::Collection>(
        _ input: inout Input
    ) -> Input.Element where Input.Element == Byte, Input.Failure == Never {
        guard let value = input.next() else {
            preconditionFailure("next() returned nil after the cursor bounds check")
        }
        return value
    }

    /// Whether `input` has moved past `checkpoint`; leaves the position unchanged.
    ///
    /// `many` and `fold` stop at an element that succeeds without consuming input,
    /// which would otherwise repeat forever.
    @inline(__always)
    private func advanced<Input: Cursor.`Protocol` & Swift::Collection>(
        _ input: inout Input,
        since checkpoint: Input.Checkpoint
    ) -> Bool where Input.Failure == Never {
        let current = input.checkpoint
        let remaining = input.count
        input.seek(to: checkpoint)
        let remainingAtCheckpoint = input.count
        input.seek(to: current)
        return remaining != remainingAtCheckpoint
    }

    extension Binary.Machine {

        @usableFromInline
        static func run<Input: Cursor.`Protocol` & Swift::Collection, Output>(
            program: Machine::Machine.Program<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>,
            root: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID,
            input: inout Input,
            as outputType: Output.Type
        ) throws(Fault) -> Output where Input.Element == Byte, Input.Failure == Never {
            try evaluate(program: program, root: root, input: &input)[as: Output.self]
        }

        static func evaluate<Input: Cursor.`Protocol` & Swift::Collection>(
            program: Machine::Machine.Program<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>,
            root: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID,
            input: inout Input
        ) throws(Fault) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked> where Input.Element == Byte, Input.Failure == Never {

            let stackCapacity = (program.depth.map { Int(clamping: $0) } ?? 10_000) * 4
            var frames: [Binary.Machine.Frame<Input.Checkpoint>] = []
            frames.reserveCapacity(stackCapacity)

            var current = root
            var arena = Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.Arena(capacity: Cardinal(UInt(stackCapacity * 2)))
            var depth = 0
            var pendingHandle: Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.Handle? = nil
            var instructionError: Fault? = nil

            interpreterLoop: while true {

                if let handle = pendingHandle {
                    pendingHandle = nil
                    let value = arena.release(handle)

                    if frames.isEmpty {
                        return value
                    }

                    let frame = frames.removeLast()

                    switch frame {
                    case .map(let transform):
                        pendingHandle = arena.allocate(transform.apply(using: program.captures, value))

                    case .tryMap(let transform):
                        do throws(Fault) {
                            pendingHandle = arena.allocate(
                                try transform.apply(using: program.captures, value)
                            )
                        } catch {
                            instructionError = error
                        }

                    case .flatMap(let next):
                        current = next.next(using: program.captures, value)
                        continue interpreterLoop

                    case .sequence(.second(let b, let combine)):
                        frames.append(
                            .sequence(.combine(firstHandle: arena.allocate(value), combine: combine))
                        )
                        current = b
                        continue interpreterLoop

                    case .sequence(.combine(let firstHandle, let combine)):
                        pendingHandle = arena.allocate(
                            combine.combine(using: program.captures, arena.release(firstHandle), value)
                        )

                    case .oneOf:
                        pendingHandle = arena.allocate(value)

                    case .many(let child, let savedCheckpoint, var resultHandles, let finalize):
                        guard advanced(&input, since: savedCheckpoint) else {
                            var results: [Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>] = []
                            results.reserveCapacity(resultHandles.count)
                            for h in resultHandles { results.append(arena.release(h)) }
                            pendingHandle = arena.allocate(
                                finalize.finalize(using: program.captures, results)
                            )
                            continue interpreterLoop
                        }
                        resultHandles.append(arena.allocate(value))
                        frames.append(
                            .many(
                                child: child,
                                savedCheckpoint: input.checkpoint,
                                resultHandles: resultHandles,
                                finalize: finalize
                            )
                        )
                        current = child
                        continue interpreterLoop

                    case .fold(let child, let savedCheckpoint, let accHandle, let combine):
                        guard advanced(&input, since: savedCheckpoint) else {
                            pendingHandle = accHandle
                            continue interpreterLoop
                        }
                        let acc = arena.release(accHandle)
                        let newAcc = combine.combine(using: program.captures, acc, value)
                        frames.append(
                            .fold(
                                child: child,
                                savedCheckpoint: input.checkpoint,
                                accumulatorHandle: arena.allocate(newAcc),
                                combine: combine
                            )
                        )
                        current = child
                        continue interpreterLoop

                    case .optional(_, let wrapSome, let noneHandle):

                        _ = arena.release(noneHandle)
                        pendingHandle = arena.allocate(wrapSome.apply(using: program.captures, value))

                    case .recursiveExit:
                        depth -= 1
                        pendingHandle = arena.allocate(value)

                    case .extra(let never):
                        switch never {}
                    }

                    if instructionError == nil {
                        continue interpreterLoop
                    }
                }

                if let error = instructionError {
                    instructionError = nil
                    var recovered = false
                    while let recoveryFrame = frames.popLast() {
                        switch recoveryFrame {
                        case .oneOf(let alternatives, let index, let savedCheckpoint):
                            guard index < alternatives.count else { break }
                            input.seek(to: savedCheckpoint)
                            frames.append(
                                .oneOf(
                                    alternatives: alternatives,
                                    index: index + 1,
                                    savedCheckpoint: savedCheckpoint
                                )
                            )
                            current = alternatives[index]
                            recovered = true

                        case .many(_, let savedCheckpoint, let resultHandles, let finalize):
                            input.seek(to: savedCheckpoint)
                            var results: [Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>] = []
                            results.reserveCapacity(resultHandles.count)
                            for h in resultHandles { results.append(arena.release(h)) }
                            pendingHandle = arena.allocate(
                                finalize.finalize(using: program.captures, results)
                            )
                            recovered = true

                        case .fold(_, let savedCheckpoint, let accHandle, _):
                            input.seek(to: savedCheckpoint)
                            pendingHandle = accHandle
                            recovered = true

                        case .optional(let savedCheckpoint, _, let noneHandle):
                            input.seek(to: savedCheckpoint)
                            pendingHandle = noneHandle
                            recovered = true

                        case .recursiveExit:
                            depth -= 1

                        case .map, .tryMap, .flatMap, .sequence, .extra:
                            continue
                        }
                        if recovered { break }
                    }
                    if !recovered { throw error }
                    continue interpreterLoop
                }

                let node = program[current]

                switch node {
                case .leaf(let instruction):
                    let remaining = Index<Byte>.Count(Cardinal(UInt(input.count)))

                    switch instruction {
                    case .take1:
                        if remaining < .one {
                            instructionError = .insufficientBytes(need: .one, have: remaining)
                        } else {
                            pendingHandle = arena.allocate(.make(advanceProvenInBounds(&input)))
                        }

                    case .take(let n):
                        let need = Index<Byte>.Count(Cardinal(UInt(n)))
                        if remaining < need {
                            instructionError = .insufficientBytes(need: need, have: remaining)
                        } else {
                            var bytes: [Byte] = []
                            bytes.reserveCapacity(n)
                            for _ in 0..<n { bytes.append(advanceProvenInBounds(&input)) }
                            pendingHandle = arena.allocate(.make(bytes))
                        }

                    case .skip(let n):
                        let need = Index<Byte>.Count(Cardinal(UInt(n)))
                        if remaining < need {
                            instructionError = .insufficientBytes(need: need, have: remaining)
                        } else {
                            for _ in 0..<n { _ = advanceProvenInBounds(&input) }
                            pendingHandle = arena.allocate(.make(()))
                        }

                    case .peek:
                        if input.isEmpty {
                            pendingHandle = arena.allocate(.make(Byte?.none))
                        } else {
                            let cp = input.checkpoint
                            let byte = advanceProvenInBounds(&input)
                            input.seek(to: cp)
                            pendingHandle = arena.allocate(.make(Byte?(byte)))
                        }

                    case .byte(let expected):
                        if remaining < .one {
                            instructionError = .insufficientBytes(need: .one, have: remaining)
                        } else {
                            let cp = input.checkpoint
                            let byte = advanceProvenInBounds(&input)
                            if byte != expected {
                                input.seek(to: cp)
                                instructionError = .unexpectedByte(expected: expected, found: byte)
                            } else {
                                pendingHandle = arena.allocate(.make(byte))
                            }
                        }

                    case .bytes(let expected):
                        let n = expected.count
                        let need = Index<Byte>.Count(Cardinal(UInt(n)))
                        if remaining < need {
                            instructionError = .insufficientBytes(need: need, have: remaining)
                        } else {

                            let cp = input.checkpoint
                            var found: [Byte] = []
                            found.reserveCapacity(n)
                            var mismatch = false

                            for expectedByte in expected {
                                let actual = advanceProvenInBounds(&input)
                                found.append(actual)
                                if actual != expectedByte { mismatch = true }
                            }

                            if mismatch {

                                input.seek(to: cp)
                                instructionError = .unexpectedBytes(expected: expected, found: found)
                            } else {

                                pendingHandle = arena.allocate(.make(expected))
                            }
                        }

                    case .satisfy(let predicate):
                        if remaining < .one {
                            instructionError = .insufficientBytes(need: .one, have: remaining)
                        } else {
                            let cp = input.checkpoint
                            let byte = advanceProvenInBounds(&input)
                            if predicate(byte) {
                                pendingHandle = arena.allocate(.make(byte))
                            } else {
                                input.seek(to: cp)
                                instructionError = .predicateFailed(byte: byte)
                            }
                        }

                    case .takeWhile(let predicate):
                        var bytes: [Byte] = []
                        while !input.isEmpty {
                            let cp = input.checkpoint
                            let byte = advanceProvenInBounds(&input)
                            guard predicate(byte) else {
                                input.seek(to: cp)
                                break
                            }
                            bytes.append(byte)
                        }
                        pendingHandle = arena.allocate(.make(bytes))

                    case .skipWhile(let predicate):
                        while !input.isEmpty {
                            let cp = input.checkpoint
                            let byte = advanceProvenInBounds(&input)
                            if !predicate(byte) {
                                input.seek(to: cp)
                                break
                            }
                        }
                        pendingHandle = arena.allocate(.make(()))

                    case .end:
                        if !input.isEmpty {
                            instructionError = .expectedEnd(remaining: remaining)
                        } else {
                            pendingHandle = arena.allocate(.make(()))
                        }

                    case .require(let n):
                        let need = Index<Byte>.Count(Cardinal(UInt(n)))
                        if remaining < need {
                            instructionError = .insufficientBytes(need: need, have: remaining)
                        } else {
                            pendingHandle = arena.allocate(.make(()))
                        }

                    case .u8:
                        if remaining < .one {
                            instructionError = .insufficientBytes(need: .one, have: remaining)
                        } else {
                            let byte = advanceProvenInBounds(&input)
                            pendingHandle = arena.allocate(.make(byte.bitPattern))
                        }

                    case .u16le:
                        if remaining < Index<Byte>.Count(Cardinal(2)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(2)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(.make(b0 | (b1 << 8)))
                        }

                    case .u16be:
                        if remaining < Index<Byte>.Count(Cardinal(2)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(2)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(.make((b0 << 8) | b1))
                        }

                    case .u32le:
                        if remaining < Index<Byte>.Count(Cardinal(4)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(4)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b2 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b3 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(
                                .make(b0 | (b1 << 8) | (b2 << 16) | (b3 << 24))
                            )
                        }

                    case .u32be:
                        if remaining < Index<Byte>.Count(Cardinal(4)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(4)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b2 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b3 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(
                                .make((b0 << 24) | (b1 << 16) | (b2 << 8) | b3)
                            )
                        }

                    case .u64le:
                        if remaining < Index<Byte>.Count(Cardinal(8)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(8)),
                                have: remaining
                            )
                        } else {
                            var result: UInt64 = 0
                            for i in (0..<8) {
                                result |= UInt64(advanceProvenInBounds(&input).bitPattern) << (i * 8)
                            }
                            pendingHandle = arena.allocate(.make(result))
                        }

                    case .u64be:
                        if remaining < Index<Byte>.Count(Cardinal(8)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(8)),
                                have: remaining
                            )
                        } else {
                            var result: UInt64 = 0
                            for _ in 0..<8 {
                                result = (result << 8) | UInt64(advanceProvenInBounds(&input).bitPattern)
                            }
                            pendingHandle = arena.allocate(.make(result))
                        }

                    case .i8:
                        if remaining < .one {
                            instructionError = .insufficientBytes(need: .one, have: remaining)
                        } else {
                            pendingHandle = arena.allocate(
                                .make(Int8(bitPattern: advanceProvenInBounds(&input).bitPattern))
                            )
                        }

                    case .i16le:
                        if remaining < Index<Byte>.Count(Cardinal(2)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(2)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(
                                .make(Int16(bitPattern: b0 | (b1 << 8)))
                            )
                        }

                    case .i16be:
                        if remaining < Index<Byte>.Count(Cardinal(2)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(2)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt16(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(
                                .make(Int16(bitPattern: (b0 << 8) | b1))
                            )
                        }

                    case .i32le:
                        if remaining < Index<Byte>.Count(Cardinal(4)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(4)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b2 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b3 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(
                                .make(Int32(bitPattern: b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)))
                            )
                        }

                    case .i32be:
                        if remaining < Index<Byte>.Count(Cardinal(4)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(4)),
                                have: remaining
                            )
                        } else {
                            let b0 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b1 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b2 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            let b3 = UInt32(advanceProvenInBounds(&input).bitPattern)
                            pendingHandle = arena.allocate(
                                .make(Int32(bitPattern: (b0 << 24) | (b1 << 16) | (b2 << 8) | b3))
                            )
                        }

                    case .i64le:
                        if remaining < Index<Byte>.Count(Cardinal(8)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(8)),
                                have: remaining
                            )
                        } else {
                            var result: UInt64 = 0
                            for i in (0..<8) {
                                result |= UInt64(advanceProvenInBounds(&input).bitPattern) << (i * 8)
                            }
                            pendingHandle = arena.allocate(.make(Int64(bitPattern: result)))
                        }

                    case .i64be:
                        if remaining < Index<Byte>.Count(Cardinal(8)) {
                            instructionError = .insufficientBytes(
                                need: Index<Byte>.Count(Cardinal(8)),
                                have: remaining
                            )
                        } else {
                            var result: UInt64 = 0
                            for _ in 0..<8 {
                                result = (result << 8) | UInt64(advanceProvenInBounds(&input).bitPattern)
                            }
                            pendingHandle = arena.allocate(.make(Int64(bitPattern: result)))
                        }

                    case .uleb128:

                        var result: UInt64 = 0
                        var shift: Int = 0
                        var done = false
                        do throws(Binary.LEB128.Error) {
                            while !done {
                                guard !input.isEmpty else {
                                    instructionError = .insufficientBytes(need: .one, have: .zero)
                                    break
                                }
                                let byte = advanceProvenInBounds(&input)
                                done = try Binary.LEB128.Decode.unsigned(
                                    byte: byte.bitPattern,
                                    into: &result,
                                    shift: &shift
                                )
                            }
                            if done { pendingHandle = arena.allocate(.make(result)) }
                        } catch {
                            instructionError = .leb128Overflow
                        }

                    case .sleb128:
                        var result: Int64 = 0
                        var shift: Int = 0
                        var done = false
                        do throws(Binary.LEB128.Error) {
                            while !done {
                                guard !input.isEmpty else {
                                    instructionError = .insufficientBytes(need: .one, have: .zero)
                                    break
                                }
                                let byte = advanceProvenInBounds(&input)
                                done = try Binary.LEB128.Decode.signed(
                                    byte: byte.bitPattern,
                                    into: &result,
                                    shift: &shift
                                )
                            }
                            if done { pendingHandle = arena.allocate(.make(result)) }
                        } catch {
                            instructionError = .leb128Overflow
                        }

                    case .embedded(let embeddedProgram, let embeddedRoot):
                        do throws(Fault) {
                            let value = try evaluate(
                                program: embeddedProgram,
                                root: embeddedRoot,
                                input: &input
                            )
                            pendingHandle = arena.allocate(value)
                        } catch {
                            instructionError = error
                        }
                    }

                case .pure(let value):
                    pendingHandle = arena.allocate(value)

                case .map(let child, let transform):
                    frames.append(.map(transform: transform))
                    current = child

                case .tryMap(let child, let transform):
                    frames.append(.tryMap(transform: transform))
                    current = child

                case .flatMap(let child, let next):
                    frames.append(.flatMap(next: next))
                    current = child

                case .sequence(let a, let b, let combine):
                    frames.append(.sequence(.second(b: b, combine: combine)))
                    current = a

                case .oneOf(let alternatives):
                    guard !alternatives.isEmpty else {
                        instructionError = .noAlternativesMatched
                        continue interpreterLoop
                    }
                    if alternatives.count > 1 {
                        frames.append(
                            .oneOf(
                                alternatives: alternatives,
                                index: 1,
                                savedCheckpoint: input.checkpoint
                            )
                        )
                    }
                    current = alternatives[0]

                case .many(let child, let finalize):
                    frames.append(
                        .many(
                            child: child,
                            savedCheckpoint: input.checkpoint,
                            resultHandles: [],
                            finalize: finalize
                        )
                    )
                    current = child

                case .fold(let child, let initial, let combine):
                    frames.append(
                        .fold(
                            child: child,
                            savedCheckpoint: input.checkpoint,
                            accumulatorHandle: arena.allocate(initial),
                            combine: combine
                        )
                    )
                    current = child

                case .optional(let child, let wrapSome, let noneValue):
                    frames.append(
                        .optional(
                            savedCheckpoint: input.checkpoint,
                            wrapSome: wrapSome,
                            noneHandle: arena.allocate(noneValue)
                        )
                    )
                    current = child

                case .ref(let target):
                    if let limit = program.depth.map({ Int(clamping: $0) }), depth >= limit {
                        instructionError = .depthExceeded(limit: limit)
                    } else {
                        depth += 1
                        frames.append(.recursiveExit)
                        current = target
                    }

                case .hole:
                    instructionError = .malformed
                }
            }
        }
    }
#endif
