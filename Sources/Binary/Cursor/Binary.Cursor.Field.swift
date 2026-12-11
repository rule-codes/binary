#if Cursor
    public enum __BinaryCursorField: Sendable, Equatable {

        case reader

        case writer
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        public typealias Field = __BinaryCursorField
    }

    extension __BinaryCursorField: CustomStringConvertible {

        public var description: String {
            switch self {
            case .reader: return "readerIndex"
            case .writer: return "writerIndex"
            }
        }
    }
#endif
