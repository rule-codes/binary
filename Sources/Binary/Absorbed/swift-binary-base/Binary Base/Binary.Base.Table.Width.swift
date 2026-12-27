#if Base
    extension Binary.Base.Table {

        @frozen
        @usableFromInline
        enum Width {

            case quartet

            case quintet

            case sextet

            init?(bits: Int) {
                switch bits {
                case 4: self = .quartet
                case 5: self = .quintet
                case 6: self = .sextet
                default: return nil
                }
            }
        }
    }

    extension Binary.Base.Table.Width {

        @inline(__always)
        var bits: Int {
            switch self {
            case .quartet: 4
            case .quintet: 5
            case .sextet: 6
            }
        }

        @inline(__always)
        var characters: Int {
            switch self {
            case .quartet: 2
            case .quintet: 8
            case .sextet: 4
            }
        }

        @usableFromInline
        var radix: Int {
            switch self {
            case .quartet: 16
            case .quintet: 32
            case .sextet: 64
            }
        }

        @usableFromInline
        var short: Int {
            switch self {
            case .quartet: 7
            case .quintet: 5
            case .sextet: 9
            }
        }
    }
#endif
