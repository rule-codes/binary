#if Parser
    public import Binary

    extension Binary.Parse {

        public enum Failure: Swift::Error, Equatable {

            case insufficient(needed: Int)

            case malformed

            case outOfRange
        }
    }

    extension Binary.Parse.Failure: Swift.Hashable {}
#endif
