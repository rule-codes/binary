#if Base
    extension Binary.Base.Encode {

        @frozen public enum Error: Swift.Error, Hashable {

            case full
        }
    }
#endif
