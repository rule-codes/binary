#if Parser
    import Binary
    import Byte
    import Cardinal
    import Cursor
    import Index
    import Machine
    import Ordinal
    import Tagged

    extension Binary.Machine {

        struct Run<Input: Cursor.`Protocol` & Swift::Collection>
        where Input.Element == Byte, Input.Failure == Never {
            let program: Machine::Machine.Program<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>
            var frames: [Frame<Input.Checkpoint>] = []
            var results: [[Value]] = []
            var depth = 0

            init(program: Machine::Machine.Program<Instruction, Fault, Machine::Machine.Capture.Mode.Unchecked>) {
                self.program = program
                frames.reserveCapacity(16)
            }
        }
    }

    extension Binary.Machine.Run {

        mutating func value(
            of root: Binary.Machine.Node.ID,
            from input: inout Input
        ) throws(Binary.Machine.Fault) -> Binary.Machine.Value {
            var step = Binary.Machine.Step.enter(root)
            while true {
                do throws(Binary.Machine.Fault) {
                    switch step {
                    case .enter(let node):
                        step = try enter(Self.fitting(program[node]), input: &input)

                    case .resume(let value):
                        guard let frame = frames.popLast() else { return value }
                        step = try resume(frame, with: value, input: &input)
                    }
                } catch {
                    step = try recover(from: error, input: &input)
                }
            }
        }

        @inline(__always)
        private mutating func enter(
            _ node: Binary.Machine.Node,
            input: inout Input
        ) throws(Binary.Machine.Fault) -> Binary.Machine.Step {
            switch node {
            case .leaf(let instruction):
                return .resume(try instruction.value(from: &input))

            case .pure(let value):
                return .resume(value)

            case .map(let child, let transform):
                frames.append(.map(transform))
                return .enter(child)

            case .tryMap(let child, let transform):
                frames.append(.tryMap(transform))
                return .enter(child)

            case .flatMap(let child, let next):
                frames.append(.flatMap(next))
                return .enter(child)

            case .sequence(let first, let second, let combine):
                frames.append(.second(second, combine: combine))
                return .enter(first)

            case .oneOf(let alternatives):
                guard let first = alternatives.first else { throw .noAlternativesMatched }
                frames.append(.choice(rest: alternatives.dropFirst(), start: input.checkpoint))
                return .enter(first)

            case .many(let child, let finalize):
                results.append([])
                frames.append(.many(child: child, start: input.checkpoint, finalize: finalize))
                return .enter(child)

            case .fold(let child, let initial, let combine):
                frames.append(.fold(child: child, start: input.checkpoint, accumulated: initial, combine: combine))
                return .enter(child)

            case .optional(let child, let some, let none):
                frames.append(.optional(start: input.checkpoint, some: some, none: none))
                return .enter(child)

            case .ref(let target):
                let limit = program.depth.map { Int(clamping: $0) } ?? .max
                guard depth < limit else { throw .depthExceeded(limit: limit) }
                frames.append(.leave(depth: depth))
                depth += 1
                return .enter(target)

            case .hole:
                throw .malformed
            }
        }

        @inline(__always)
        private mutating func resume(
            _ frame: Binary.Machine.Frame<Input.Checkpoint>,
            with value: Binary.Machine.Value,
            input: inout Input
        ) throws(Binary.Machine.Fault) -> Binary.Machine.Step {
            switch frame {
            case .map(let transform):
                return .resume(try Self.fitting(transform.apply(using: program.captures, value)))

            case .tryMap(let transform):
                return .resume(try Self.fitting(try transform.apply(using: program.captures, value)))

            case .flatMap(let next):
                return .enter(try Self.fitting(next.next(using: program.captures, value)))

            case .second(let second, let combine):
                frames.append(.combine(first: value, combine: combine))
                return .enter(second)

            case .combine(let first, let combine):
                return .resume(try Self.fitting(combine.combine(using: program.captures, first, value)))

            case .choice:
                return .resume(value)

            case .many(let child, let start, let finalize):
                var values = collected()
                let end = input.checkpoint
                guard end != start else {
                    return .resume(try Self.fitting(finalize.finalize(using: program.captures, values)))
                }
                values.append(value)
                results.append(values)
                frames.append(.many(child: child, start: end, finalize: finalize))
                return .enter(child)

            case .fold(let child, let start, let accumulated, let combine):
                let end = input.checkpoint
                guard end != start else { return .resume(accumulated) }
                let next = try Self.fitting(combine.combine(using: program.captures, accumulated, value))
                frames.append(.fold(child: child, start: end, accumulated: next, combine: combine))
                return .enter(child)

            case .optional(_, let some, _):
                return .resume(try Self.fitting(some.apply(using: program.captures, value)))

            case .leave(let depth):
                self.depth = depth
                return .resume(value)
            }
        }

        @inline(__always)
        static func fitting<Part>(_ part: Part?) throws(Binary.Machine.Fault) -> Part {
            guard let part else { throw .malformed }
            return part
        }

        private mutating func collected() -> [Binary.Machine.Value] {
            var values: [Binary.Machine.Value] = []
            if let last = results.popLast() { values = last }
            return values
        }

        private mutating func recover(
            from fault: Binary.Machine.Fault,
            input: inout Input
        ) throws(Binary.Machine.Fault) -> Binary.Machine.Step {
            while let frame = frames.popLast() {
                switch frame {
                case .choice(var rest, let start):
                    guard let next = rest.popFirst() else { continue }
                    input.seek(to: start)
                    frames.append(.choice(rest: rest, start: start))
                    return .enter(next)

                case .many(_, let start, let finalize):
                    input.seek(to: start)
                    return .resume(try Self.fitting(finalize.finalize(using: program.captures, collected())))

                case .fold(_, let start, let accumulated, _):
                    input.seek(to: start)
                    return .resume(accumulated)

                case .optional(let start, _, let none):
                    input.seek(to: start)
                    return .resume(none)

                case .leave(let depth):
                    self.depth = depth

                case .map, .tryMap, .flatMap, .second, .combine:
                    continue
                }
            }
            throw fault
        }
    }
#endif
