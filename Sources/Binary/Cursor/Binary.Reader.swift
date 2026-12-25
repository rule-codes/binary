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
            return Cardinal(UInt(end - start))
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
            return Cardinal(UInt(end - reader))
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

            _readerIndex = Ordinal(UInt(newIndex))
        }

        @inlinable
        public mutating func move(
            __unchecked: Void = (),
            by offset: Difference
        ) {
            let currentReader = Int(bitPattern: _readerIndex)
            let start = Int(bitPattern: _start)
            let end = Int(bitPattern: _end)
            let offsetValue = _binaryWrappingOffset(offset)

            let newIndex = currentReader &+ offsetValue
            precondition(newIndex >= start && newIndex <= end)
            _readerIndex = Ordinal(UInt(newIndex))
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

        @inlinable
        public mutating func move(
            __unchecked: Void = (),
            to position: Ordinal
        ) {
            precondition(Int(exactly: position) != nil, "Binary position is not representable as Int")
            precondition(position >= _start && position <= _end)
            _readerIndex = position
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public mutating func reset() {
            _readerIndex = _start
        }
    }

    extension Binary.Reader where Storage: ~Copyable & ~Escapable {

        @inlinable
        public var bytes: Swift::Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                let readerIdx = Int(bitPattern: _readerIndex)
                let end = Int(bitPattern: _end)
                return storage.span.extracting(readerIdx..<end)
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
            guard _readerIndex < _end else { return nil }
            return storage.span[Int(bitPattern: _readerIndex)]
        }

        @inlinable
        public mutating func byte() throws(Binary.Reader<Storage>.Error) -> Byte {
            let next = try _index(after: 1)
            let byte = storage.span[Int(bitPattern: _readerIndex)]
            _readerIndex = next
            return byte
        }

        @inlinable
        internal func _index(
            after count: Cardinal
        ) throws(Binary.Reader<Storage>.Error) -> Ordinal {
            guard let length = Int(exactly: count) else { throw .overflow }
            let (next, overflow) = Int(bitPattern: _readerIndex).addingReportingOverflow(length)
            guard !overflow else { throw .overflow }
            guard next <= Int(bitPattern: _end) else {
                throw .bounds(
                    value: next,
                    lower: Int(bitPattern: _start),
                    upper: Int(bitPattern: _end)
                )
            }
            return Ordinal(UInt(next))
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
            let lower = Int(bitPattern: _readerIndex)
            var result = Integer(
                _assembling: storage.span.extracting(lower..<lower + length),
                endianness: endianness
            )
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
                var position = Int(bitPattern: _readerIndex)
                while position < Int(bitPattern: _end) {
                    let byte = storage.span[position].bitPattern
                    position += 1
                    let done =
                        Integer.isSigned
                        ? try Binary.LEB128.Decode.signed(byte: byte, into: &result, shift: &shift)
                        : try Binary.LEB128.Decode.unsigned(byte: byte, into: &result, shift: &shift)
                    if done {
                        _readerIndex = Ordinal(UInt(position))
                        return result
                    }
                }
                throw .unterminated
            }
        }
    #endif
#endif
