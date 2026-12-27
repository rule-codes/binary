#if Parser
    import Binary
    import Machine

    extension Binary.Machine {

        enum Frame<Checkpoint> {
            case map(Machine::Machine.Transform.Erased<Machine::Machine.Capture.Mode.Unchecked>)

            case tryMap(Machine::Machine.Transform.Throwing<Machine::Machine.Capture.Mode.Unchecked, Fault>)

            case flatMap(Machine::Machine.Next.Erased<Machine::Machine.Capture.Mode.Unchecked, Node.ID>)

            case second(Node.ID, combine: Machine::Machine.Combine.Erased<Machine::Machine.Capture.Mode.Unchecked>)

            case combine(first: Value, combine: Machine::Machine.Combine.Erased<Machine::Machine.Capture.Mode.Unchecked>)

            case choice(rest: ArraySlice<Node.ID>, start: Checkpoint)

            case many(
                child: Node.ID,
                start: Checkpoint,
                finalize: Machine::Machine.Finalize.Array<Machine::Machine.Capture.Mode.Unchecked>
            )

            case fold(
                child: Node.ID,
                start: Checkpoint,
                accumulated: Value,
                combine: Machine::Machine.Combine.Erased<Machine::Machine.Capture.Mode.Unchecked>
            )

            case optional(
                start: Checkpoint,
                some: Machine::Machine.Transform.Erased<Machine::Machine.Capture.Mode.Unchecked>,
                none: Value
            )

            case leave(depth: Int)
        }
    }
#endif
