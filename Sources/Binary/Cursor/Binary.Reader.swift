#if Cursor
    public import Byte
    public import Cardinal
    public import Difference
    public import Ordinal
    public import Span

    extension Binary {

        public struct Reader<Storage: Span::__Span.`Protocol` & ~Copyable & ~Escapable>: ~Copyable,
            ~Escapable
        where Storage.Element == Byte {

            public let storage: Storage

            @usableFromInline
            internal let _count: Cardinal

            @usableFromInline
            internal var _readerIndex: Ordinal

            @inlinable
            @_lifetime(copy storage)
            public init(storage: consuming Storage) {
                let byteCount = storage.span.count
                self.storage = storage
                self._count = Cardinal(UInt(byteCount))
                self._readerIndex = .zero
            }
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        public var index: Ordinal {
            _readerIndex
        }

        public var count: Cardinal {
            _count
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        @_lifetime(copy storage)
        public init(
            storage: consuming Storage,
            index readerIndex: Ordinal
        ) throws(Binary.Reader<Storage>.Error) {
            let byteCount = storage.span.count
            let count = Cardinal(UInt(byteCount))

            guard let readerValue = Int(exactly: readerIndex) else { throw .overflow }

            guard readerIndex <= count else {
                throw .bounds(
                    value: readerValue,
                    lower: 0,
                    upper: Int(bitPattern: count)
                )
            }

            self.storage = storage
            self._count = count
            self._readerIndex = readerIndex
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public var remaining: Cardinal {

            let reader = Int(bitPattern: _readerIndex)
            let count = Int(bitPattern: _count)
            return Cardinal(UInt(count - reader))
        }

        @inlinable
        public var hasRemaining: Bool {
            _readerIndex < _count
        }

        @inlinable
        public var isAtEnd: Bool {
            _readerIndex >= _count
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func move(
            by offset: Difference
        ) throws(Binary.Reader<Storage>.Error) {
            let currentReader = Int(bitPattern: _readerIndex)
            let count = Int(bitPattern: _count)
            guard let offsetValue = Int(exactly: offset) else { throw .overflow }

            let (newIndex, overflow) = currentReader.addingReportingOverflow(offsetValue)

            guard !overflow else {
                throw .overflow
            }

            guard newIndex >= 0 else {
                throw .bounds(
                    value: newIndex,
                    lower: 0,
                    upper: count
                )
            }

            guard newIndex <= count else {
                throw .bounds(
                    value: newIndex,
                    lower: 0,
                    upper: count
                )
            }

            _readerIndex = Ordinal(UInt(newIndex))
        }

        @inlinable
        public mutating func move(
            __unchecked: Void = (),
            by offset: Difference
        ) {
            let currentReader = Int(bitPattern: _readerIndex)
            let count = Int(bitPattern: _count)
            let offsetValue = _binaryWrappingOffset(offset)

            let newIndex = currentReader &+ offsetValue
            precondition(newIndex >= 0 && newIndex <= count)
            _readerIndex = Ordinal(UInt(newIndex))
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func move(
            to position: Ordinal
        ) throws(Binary.Reader<Storage>.Error) {
            let count = Int(bitPattern: _count)
            guard let positionValue = Int(exactly: position) else { throw .overflow }

            guard positionValue <= count else {
                throw .bounds(
                    value: positionValue,
                    lower: 0,
                    upper: count
                )
            }

            _readerIndex = position
        }

        @inlinable
        public mutating func move(
            __unchecked: Void = (),
            to position: Ordinal
        ) {
            let count = Int(bitPattern: _count)
            guard let positionValue = Int(exactly: position) else {
                preconditionFailure("Binary position is not representable as Int")
            }
            precondition(positionValue <= count)
            _readerIndex = position
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func reset() {
            _readerIndex = .zero
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public var bytes: Swift::Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                let readerIdx = Int(bitPattern: _readerIndex)
                let storageCount = Int(bitPattern: _count)
                return storage.span.extracting(readerIdx..<storageCount)
            }
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: bridges to pointer-based APIs; `bytes` is the safe form, and removing this name needs its users repaired together.
        public func withUnsafeBytes<R, E: Swift::Error>(
            _ body: (UnsafeRawBufferPointer) throws(E) -> R
        ) throws(E) -> R {
            let span = bytes
            return try span.withUnsafeBytes {
                (rawBuffer: UnsafeRawBufferPointer) throws(E) -> R in
                try unsafe body(rawBuffer)
            }
        }
    }
#endif
