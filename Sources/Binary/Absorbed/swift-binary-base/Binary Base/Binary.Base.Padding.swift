#if Base
    extension Binary.Base {

        @frozen public enum Padding: Hashable {

            case absent

            case optional

            case required
        }
    }
#endif
