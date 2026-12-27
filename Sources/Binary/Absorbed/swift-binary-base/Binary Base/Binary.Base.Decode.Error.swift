#if Base
    public import Byte
    public import Cardinal
    public import Ordinal

    extension Binary.Base.Decode {

        @frozen public enum Error: Swift.Error, Hashable {

            case length(Cardinal)

            case character(Byte, at: Ordinal)

            case full
        }
    }
#endif
