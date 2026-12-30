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
            internal let _start: Ordinal

            @usableFromInline
            internal let _end: Ordinal

            @usableFromInline
            internal var _readerIndex: Ordinal

            @inlinable
            @_lifetime(copy storage)
            public init(storage: consuming Storage) {
                let byteCount = storage.span.count
                self.storage = storage
                self._start = .zero
                self._end = Ordinal(UInt(byteCount))
                self._readerIndex = .zero
            }

            @inlinable
            @_lifetime(copy storage)
            internal init(_unchecked storage: consuming Storage, start: Ordinal, end: Ordinal) {
                self.storage = storage
                self._start = start
                self._end = end
                self._readerIndex = start
            }
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        public var index: Ordinal {
            _readerIndex
        }

        public var start: Ordinal {
            _start
        }

        public var end: Ordinal {
            _end
        }

        public var count: Cardinal {
            let start = Int(bitPattern: _start)
            let end = Int(bitPattern: _end)
            return Cardinal(UInt(bitPattern: end &- start))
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
            self._start = .zero
            self._end = Ordinal(UInt(byteCount))
            self._readerIndex = readerIndex
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        @_lifetime(copy storage)
        public init(
            storage: consuming Storage,
            start: Ordinal,
            end: Ordinal
        ) throws(Binary.Reader<Storage>.Error) {
            let byteCount = storage.span.count
            guard let lower = Int(exactly: start), let upper = Int(exactly: end) else {
                throw .overflow
            }
            guard upper <= byteCount else {
                throw .bounds(value: upper, lower: 0, upper: byteCount)
            }
            guard lower <= upper else {
                throw .bounds(value: lower, lower: 0, upper: upper)
            }
            self.init(_unchecked: storage, start: start, end: end)
        }
    }

    extension Binary.Reader: Swift::Sendable
    where Storage: Swift::Sendable & ~Copyable & ~Escapable {}

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public var remaining: Cardinal {

            let reader = Int(bitPattern: _readerIndex)
            let end = Int(bitPattern: _end)
            return Cardinal(UInt(bitPattern: end &- reader))
        }

        @inlinable
        public var hasRemaining: Bool {
            _readerIndex < _end
        }

        @inlinable
        public var isAtEnd: Bool {
            _readerIndex >= _end
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func move(
            by offset: Difference
        ) throws(Binary.Reader<Storage>.Error) {
            let currentReader = Int(bitPattern: _readerIndex)
            let start = Int(bitPattern: _start)
            let end = Int(bitPattern: _end)
            guard let offsetValue = Int(exactly: offset) else { throw .overflow }

            let (newIndex, overflow) = currentReader.addingReportingOverflow(offsetValue)

            guard !overflow else {
                throw .overflow
            }

            guard newIndex >= start, newIndex <= end else {
                throw .bounds(
                    value: newIndex,
                    lower: start,
                    upper: end
                )
            }

            _readerIndex = Ordinal(UInt(bitPattern: newIndex))
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func move(
            to position: Ordinal
        ) throws(Binary.Reader<Storage>.Error) {
            let start = Int(bitPattern: _start)
            let end = Int(bitPattern: _end)
            guard let positionValue = Int(exactly: position) else { throw .overflow }

            guard positionValue >= start, positionValue <= end else {
                throw .bounds(
                    value: positionValue,
                    lower: start,
                    upper: end
                )
            }

            _readerIndex = position
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func reset() {
            _readerIndex = _start
        }

        @inlinable
        public mutating func finish() {
            _readerIndex = _end
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public var bytes: Swift::Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                if let bytes = storage.span._bytes(from: _readerIndex, to: _end) { bytes } else { Swift::Span() }
            }
        }

        @inlinable
        @unsafe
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

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public var first: Byte? {
            let bytes = bytes
            return bytes.isEmpty ? nil : bytes[0]
        }

        @inlinable
        public mutating func byte() throws(Binary.Reader<Storage>.Error) -> Byte {
            let next = try _index(after: 1)
            let span = storage.span
            let position = Int(bitPattern: _readerIndex)
            guard position >= 0, position < span.count else { throw _bounds(next) }
            let byte = span[position]
            _readerIndex = next
            return byte
        }

        @inlinable
        internal func _bounds(_ position: Ordinal) -> Binary.Reader<Storage>.Error {
            .bounds(
                value: Int(bitPattern: position),
                lower: Int(bitPattern: _start),
                upper: Int(bitPattern: _end)
            )
        }

        @inlinable
        internal func _index(
            after count: Cardinal
        ) throws(Binary.Reader<Storage>.Error) -> Ordinal {
            guard let length = Int(exactly: count) else { throw .overflow }
            let (next, overflow) = Int(bitPattern: _readerIndex).addingReportingOverflow(length)
            guard !overflow else { throw .overflow }
            let position = Ordinal(UInt(bitPattern: next))
            guard position <= _end else { throw _bounds(position) }
            return position
        }
    }

    extension Binary.Reader where Storage: ~Escapable {

        @inlinable
        @_lifetime(copy self)
        public mutating func split(
            _ count: Cardinal
        ) throws(Binary.Reader<Storage>.Error) -> Binary.Reader<Storage> {
            let next = try _index(after: count)
            let piece = Binary.Reader(_unchecked: storage, start: _readerIndex, end: next)
            _readerIndex = next
            return piece
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func integer<Integer: Swift::FixedWidthInteger>(
            _: Integer.Type = Integer.self,
            byteCount: Cardinal = Cardinal(UInt(Integer.bitWidth / 8)),
            endianness: Binary.Endianness
        ) throws(Binary.Reader<Storage>.Error) -> Integer {
            guard let length = Int(exactly: byteCount),
                length >= 1, length <= Integer.bitWidth / 8
            else {
                throw .width(
                    byteCount: Int(exactly: byteCount) ?? Int.max,
                    bitWidth: Integer.bitWidth
                )
            }
            let next = try _index(after: byteCount)
            guard let bytes = storage.span._bytes(from: _readerIndex, to: next) else { throw _bounds(next) }
            var result = Integer(_assembling: bytes, endianness: endianness)
            if Integer.isSigned {
                let unused = Integer.bitWidth - length * 8
                result = (result << unused) >> unused
            }
            _readerIndex = next
            return result
        }
    }

    #if LEB128
        extension Binary.Reader where Storage: ~Copyable & ~Escapable {

            @inlinable
            public mutating func leb128<Integer: Swift::FixedWidthInteger>(
                _: Integer.Type = Integer.self
            ) throws(Binary.LEB128.Error) -> Integer {
                var result: Integer = 0
                var shift = 0
                let span = storage.span
                let end = Int(bitPattern: _end)
                var position = Int(bitPattern: _readerIndex)
                while position >= 0, position < end, position < span.count {
                    let byte = span[position].bitPattern
                    position += 1
                    let done =
                        Integer.isSigned
                        ? try Binary.LEB128.Decode.signed(byte: byte, into: &result, shift: &shift)
                        : try Binary.LEB128.Decode.unsigned(byte: byte, into: &result, shift: &shift)
                    if done {
                        _readerIndex = Ordinal(UInt(bitPattern: position))
                        return result
                    }
                }
                throw .unterminated
            }
        }
    #endif

    extension Binary.Reader: Swift.Equatable where Storage: Swift.Equatable {}
    extension Binary.Reader: Swift.Hashable where Storage: Swift.Hashable {}
#endif
