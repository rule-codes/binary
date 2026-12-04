#if Cursor
    public import Byte
    public import Cardinal
    public import Difference
    public import Ordinal
    public import Span

    extension Binary {

        public struct Cursor<Storage: Span::__Span.`Protocol` & ~Copyable & ~Escapable>: ~Copyable,
            ~Escapable
        where Storage.Element == Byte {

            public let storage: Storage

            @usableFromInline
            internal let _count: Cardinal

            @usableFromInline
            internal var _readerIndex: Ordinal

            @usableFromInline
            internal var _writerIndex: Ordinal

            @inlinable
            @_lifetime(copy storage)
            public init(storage: consuming Storage) {
                let byteCount = storage.span.count
                self.storage = storage
                self._count = Cardinal(UInt(byteCount))
                self._readerIndex = .zero
                self._writerIndex = .zero
            }
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        /// The position of the reader or of the writer.
        public subscript(_ field: Field) -> Ordinal {
            switch field {
            case .reader: _readerIndex
            case .writer: _writerIndex
            }
        }

        @available(*, deprecated, message: "rewrite: self[.reader]")
        public var readerIndex: Ordinal {
            self[.reader]
        }

        @available(*, deprecated, message: "rewrite: self[.writer]")
        public var writerIndex: Ordinal {
            self[.writer]
        }

        public var count: Cardinal {
            _count
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @inlinable
        @_lifetime(copy storage)
        public init(
            storage: consuming Storage,
            reader readerIndex: Ordinal,
            writer writerIndex: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            let byteCount = storage.span.count
            let count = Cardinal(UInt(byteCount))

            guard let readerValue = Int(exactly: readerIndex.rawValue) else {
                throw .overflow(.reader)
            }
            guard let writerValue = Int(exactly: writerIndex.rawValue) else {
                throw .overflow(.writer)
            }

            guard writerIndex >= readerIndex else {
                throw .invariant(
                    reader: readerValue,
                    writer: writerValue
                )
            }

            guard writerIndex.rawValue <= count.rawValue else {
                throw .bounds(
                    .writer,
                    value: writerValue,
                    lower: 0,
                    upper: Int(count.rawValue)
                )
            }

            self.storage = storage
            self._count = count
            self._readerIndex = readerIndex
            self._writerIndex = writerIndex
        }

        @available(*, deprecated, renamed: "init(storage:reader:writer:)")
        @inlinable
        @_lifetime(copy storage)
        public init(
            storage: consuming Storage,
            readerIndex: Ordinal,
            writerIndex: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            try self.init(storage: storage, reader: readerIndex, writer: writerIndex)
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @inlinable
        @_lifetime(copy storage)
        public init(
            __unchecked: Void = (),
            storage: consuming Storage,
            reader readerIndex: Ordinal,
            writer writerIndex: Ordinal
        ) {
            let byteCount = storage.span.count
            let count = Cardinal(UInt(byteCount))
            precondition(Int(exactly: readerIndex.rawValue) != nil)
            precondition(Int(exactly: writerIndex.rawValue) != nil)
            precondition(writerIndex >= readerIndex)
            precondition(writerIndex.rawValue <= count.rawValue)
            self.storage = storage
            self._count = count
            self._readerIndex = readerIndex
            self._writerIndex = writerIndex
        }

        @available(*, deprecated, renamed: "init(__unchecked:storage:reader:writer:)")
        @inlinable
        @_lifetime(copy storage)
        public init(
            __unchecked: Void = (),
            storage: consuming Storage,
            readerIndex: Ordinal,
            writerIndex: Ordinal
        ) {
            self.init(__unchecked: (), storage: storage, reader: readerIndex, writer: writerIndex)
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @inlinable
        /// The number of bytes between the reader and the writer.
        public var readable: Cardinal {

            let reader = Int(_readerIndex.rawValue)
            let writer = Int(_writerIndex.rawValue)
            return Cardinal(UInt(writer - reader))
        }

        @available(*, deprecated, renamed: "readable")
        @inlinable
        public var readableCount: Cardinal {
            readable
        }

        @inlinable
        /// The number of bytes between the writer and the end of the storage.
        public var writable: Cardinal {

            let writer = Int(_writerIndex.rawValue)
            let count = Int(_count.rawValue)
            return Cardinal(UInt(count - writer))
        }

        @available(*, deprecated, renamed: "writable")
        @inlinable
        public var writableCount: Cardinal {
            writable
        }

        @inlinable
        public var isReadable: Bool {
            _writerIndex > _readerIndex
        }

        @inlinable
        public var isWritable: Bool {
            _writerIndex.rawValue < _count.rawValue
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func move(
            _ field: Field,
            by offset: Difference
        ) throws(Binary.Cursor<Storage>.Error) {
            switch field {
            case .reader: try _moveReader(by: offset)
            case .writer: try _moveWriter(by: offset)
            }
        }

        @inlinable
        public mutating func move(
            __unchecked: Void = (),
            _ field: Field,
            by offset: Difference
        ) {
            switch field {
            case .reader: _moveReader(__unchecked: (), by: offset)
            case .writer: _moveWriter(__unchecked: (), by: offset)
            }
        }

        @inlinable
        public mutating func move(
            _ field: Field,
            to position: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            switch field {
            case .reader: try _setReader(to: position)
            case .writer: try _setWriter(to: position)
            }
        }

        @inlinable
        public mutating func move(
            __unchecked: Void = (),
            _ field: Field,
            to position: Ordinal
        ) {
            switch field {
            case .reader: _setReader(__unchecked: (), to: position)
            case .writer: _setWriter(__unchecked: (), to: position)
            }
        }

        @available(*, deprecated, message: "rewrite: move(.reader, by: $0)")
        @inlinable
        public mutating func moveReaderIndex(
            by offset: Difference
        ) throws(Binary.Cursor<Storage>.Error) {
            try move(.reader, by: offset)
        }

        @available(*, deprecated, message: "rewrite: move(__unchecked: $0, .reader, by: $1)")
        @inlinable
        public mutating func moveReaderIndex(
            __unchecked: Void = (),
            by offset: Difference
        ) {
            move(__unchecked: (), .reader, by: offset)
        }

        @available(*, deprecated, message: "rewrite: move(.writer, by: $0)")
        @inlinable
        public mutating func moveWriterIndex(
            by offset: Difference
        ) throws(Binary.Cursor<Storage>.Error) {
            try move(.writer, by: offset)
        }

        @available(*, deprecated, message: "rewrite: move(__unchecked: $0, .writer, by: $1)")
        @inlinable
        public mutating func moveWriterIndex(
            __unchecked: Void = (),
            by offset: Difference
        ) {
            move(__unchecked: (), .writer, by: offset)
        }

        @available(*, deprecated, message: "rewrite: move(.reader, to: $0)")
        @inlinable
        public mutating func setReaderIndex(
            to position: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            try move(.reader, to: position)
        }

        @available(*, deprecated, message: "rewrite: move(__unchecked: $0, .reader, to: $1)")
        @inlinable
        public mutating func setReaderIndex(
            __unchecked: Void = (),
            to position: Ordinal
        ) {
            move(__unchecked: (), .reader, to: position)
        }

        @available(*, deprecated, message: "rewrite: move(.writer, to: $0)")
        @inlinable
        public mutating func setWriterIndex(
            to position: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            try move(.writer, to: position)
        }

        @available(*, deprecated, message: "rewrite: move(__unchecked: $0, .writer, to: $1)")
        @inlinable
        public mutating func setWriterIndex(
            __unchecked: Void = (),
            to position: Ordinal
        ) {
            move(__unchecked: (), .writer, to: position)
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @usableFromInline
        internal mutating func _moveReader(
            by offset: Difference
        ) throws(Binary.Cursor<Storage>.Error) {
            let currentReader = Int(_readerIndex.rawValue)
            let currentWriter = Int(_writerIndex.rawValue)
            guard let offsetValue = Int(exactly: offset) else { throw .overflow(.reader) }

            let (newIndex, overflow) = currentReader.addingReportingOverflow(offsetValue)

            guard !overflow else {
                throw .overflow(.reader)
            }

            guard newIndex >= 0 else {
                throw .bounds(
                    .reader,
                    value: newIndex,
                    lower: 0,
                    upper: currentWriter
                )
            }

            guard newIndex <= currentWriter else {
                throw .invariant(reader: newIndex, writer: currentWriter)
            }

            _readerIndex = Ordinal(UInt(newIndex))
        }

        @usableFromInline
        internal mutating func _moveReader(
            __unchecked: Void = (),
            by offset: Difference
        ) {
            let currentReader = Int(_readerIndex.rawValue)
            let currentWriter = Int(_writerIndex.rawValue)
            let offsetValue = _binaryWrappingOffset(offset)

            let newIndex = currentReader &+ offsetValue
            precondition(newIndex >= 0 && newIndex <= currentWriter)
            _readerIndex = Ordinal(UInt(newIndex))
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @usableFromInline
        internal mutating func _moveWriter(
            by offset: Difference
        ) throws(Binary.Cursor<Storage>.Error) {
            let currentReader = Int(_readerIndex.rawValue)
            let currentWriter = Int(_writerIndex.rawValue)
            let count = Int(_count.rawValue)
            guard let offsetValue = Int(exactly: offset) else { throw .overflow(.writer) }

            let (newIndex, overflow) = currentWriter.addingReportingOverflow(offsetValue)

            guard !overflow else {
                throw .overflow(.writer)
            }

            guard newIndex >= currentReader else {
                throw .invariant(reader: currentReader, writer: newIndex)
            }

            guard newIndex <= count else {
                throw .bounds(
                    .writer,
                    value: newIndex,
                    lower: currentReader,
                    upper: count
                )
            }

            _writerIndex = Ordinal(UInt(newIndex))
        }

        @usableFromInline
        internal mutating func _moveWriter(
            __unchecked: Void = (),
            by offset: Difference
        ) {
            let currentReader = Int(_readerIndex.rawValue)
            let currentWriter = Int(_writerIndex.rawValue)
            let count = Int(_count.rawValue)
            let offsetValue = _binaryWrappingOffset(offset)

            let newIndex = currentWriter &+ offsetValue
            precondition(newIndex >= currentReader && newIndex <= count)
            _writerIndex = Ordinal(UInt(newIndex))
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @usableFromInline
        internal mutating func _setReader(
            to position: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            let currentWriter = Int(_writerIndex.rawValue)
            guard let positionValue = Int(exactly: position.rawValue) else {
                throw .overflow(.reader)
            }

            guard positionValue <= currentWriter else {
                throw .invariant(reader: positionValue, writer: currentWriter)
            }

            _readerIndex = position
        }

        @usableFromInline
        internal mutating func _setReader(
            __unchecked: Void = (),
            to position: Ordinal
        ) {
            let currentWriter = Int(_writerIndex.rawValue)
            guard let positionValue = Int(exactly: position.rawValue) else {
                preconditionFailure("Binary position is not representable as Int")
            }
            precondition(positionValue <= currentWriter)
            _readerIndex = position
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @usableFromInline
        internal mutating func _setWriter(
            to position: Ordinal
        ) throws(Binary.Cursor<Storage>.Error) {
            let currentReader = Int(_readerIndex.rawValue)
            let count = Int(_count.rawValue)
            guard let positionValue = Int(exactly: position.rawValue) else {
                throw .overflow(.writer)
            }

            guard positionValue >= currentReader else {
                throw .invariant(reader: currentReader, writer: positionValue)
            }

            guard positionValue <= count else {
                throw .bounds(
                    .writer,
                    value: positionValue,
                    lower: currentReader,
                    upper: count
                )
            }

            _writerIndex = position
        }

        @usableFromInline
        internal mutating func _setWriter(
            __unchecked: Void = (),
            to position: Ordinal
        ) {
            let currentReader = Int(_readerIndex.rawValue)
            let count = Int(_count.rawValue)
            guard let positionValue = Int(exactly: position.rawValue) else {
                preconditionFailure("Binary position is not representable as Int")
            }
            precondition(positionValue >= currentReader && positionValue <= count)
            _writerIndex = position
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func reset() {
            _readerIndex = .zero
            _writerIndex = .zero
        }
    }

    extension Binary.Cursor where Storage: ~Copyable & ~Escapable {

        @inlinable
        /// The bytes between the reader and the writer.
        public var bytes: Swift::Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                let readerIdx = Int(_readerIndex.rawValue)
                let writerIdx = Int(_writerIndex.rawValue)
                return storage.span.extracting(readerIdx..<writerIdx)
            }
        }

        @available(*, deprecated, renamed: "bytes")
        @inlinable
        public var readableBytes: Swift::Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                bytes
            }
        }

        @inlinable
        public func withUnsafeBytes<R, E: Swift::Error>(
            _ body: (UnsafeRawBufferPointer) throws(E) -> R
        ) throws(E) -> R {
            let span = bytes
            return try span.withUnsafeBytes {
                (rawBuffer: UnsafeRawBufferPointer) throws(E) -> R in
                try unsafe body(rawBuffer)
            }
        }

        @available(*, deprecated, renamed: "withUnsafeBytes(_:)")
        @inlinable
        public func withReadableBytes<R, E: Swift::Error>(
            _ body: (UnsafeRawBufferPointer) throws(E) -> R
        ) throws(E) -> R {
            try unsafe withUnsafeBytes(body)
        }
    }
#endif
