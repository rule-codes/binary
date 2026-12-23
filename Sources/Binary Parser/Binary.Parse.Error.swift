#if Parser
    public import Binary
    public import Byte
    public import Index
    public import Ordinal

    extension Binary.Parse {

        public enum Error: Swift::Error, Equatable {

            case end(remaining: Index<Byte>.Count)
        }
    }

    extension Binary.Parse.Error: Swift.Hashable {}
#endif
