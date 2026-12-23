#if Base
    extension Binary.Base.Decode {

        public enum Error: Swift.Error, Equatable {

            case character(at: Int)
        }
    }

    extension Binary.Base.Decode.Error: Swift.Hashable {}
#endif
