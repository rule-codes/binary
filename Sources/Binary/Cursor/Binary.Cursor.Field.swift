#if Cursor
    /// Which of the two positions of a ``Binary/Cursor``: the reader or the writer.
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

    extension __BinaryCursorError {

        @available(*, deprecated, renamed: "Binary.Cursor.Field")
        public typealias Field = __BinaryCursorField
    }
#endif
