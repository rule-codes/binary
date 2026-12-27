#if Parser
    import Binary
    import Machine

    extension Binary.Machine {

        enum Step {

            case enter(Node.ID)

            case resume(Value)
        }
    }
#endif
