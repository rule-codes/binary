#if Base
    public import Byte

    extension Binary.Base {

        @frozen public enum Padding: Hashable {

            case absent

            case optional(Byte)

            case required(Byte)
        }
    }

    extension Binary.Base.Padding {

        var pad: Byte? {
            switch self {
            case .absent: nil
            case .optional(let pad), .required(let pad): pad
            }
        }

        var isRequired: Bool {
            switch self {
            case .required: true
            case .absent, .optional: false
            }
        }
    }
#endif
