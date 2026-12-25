#if Base
    extension Binary.Base.Table {

        @frozen
        @usableFromInline
        enum Width {

            case quartet

            case quintet

            case sextet

            init(bits: Int) {
                switch bits {
                case 4: self = .quartet
                case 5: self = .quintet
                case 6: self = .sextet
                default: preconditionFailure("a symbol stands for four, five or six bits")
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
        var bytes: Int {
            switch self {
            case .quartet: 1
            case .quintet: 5
            case .sextet: 3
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
    }
#endif
