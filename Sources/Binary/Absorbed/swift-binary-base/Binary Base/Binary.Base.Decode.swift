#if Base
    extension Binary.Base {

        public enum Decode: Sendable {}
    }

    extension Binary.Base.Decode {

        /// Why a text does not decode.
        public enum Error: Swift.Error, Sendable, Equatable {

            /// The code unit at this offset of the text is not in the alphabet.
            case character(at: Int)
        }
    }
#endif
