#if Base
    extension Binary.Base.Decode {

        public enum Error: Swift.Error, Sendable, Equatable {

            case character(at: Int)
        }
    }
#endif
