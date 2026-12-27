#if Base
    public import Byte
    public import Cardinal

    extension Binary.Base {

        @frozen public struct Alphabet<let bits: Int>: Hashable {

            @usableFromInline
            let table: Table

            public init?(
                _ symbols: borrowing Span<Byte>,
                `case`: Sensitivity = .matched,
                pad: Byte = Byte(bitPattern: 0x3D)
            ) {
                guard let table = Table(symbols, bits: bits, case: `case`, pad: pad) else { return nil }
                self.table = table
            }
        }
    }

    extension Binary.Base.Alphabet {

        public init?(
            _ symbols: borrowing String,
            `case`: Binary.Base.Sensitivity = .matched,
            pad: Byte = Byte(bitPattern: 0x3D)
        ) {
            let units = symbols.utf8Span.span
            guard let alphabet = units.bytes({ Self($0, case: `case`, pad: pad) }) else { return nil }
            self = alphabet
        }

        @inlinable
        public var symbols: [Byte] { table.symbols }

        @inlinable
        public func symbol(of value: UInt8) -> Byte? { table.symbol(of: value) }

        @inlinable
        public func value(of symbol: Byte) -> UInt8? { UInt8(exactly: table.value(of: symbol.bitPattern)) }
    }

    extension Binary.Base.Alphabet {

        public func length(encoding count: Cardinal, padding: Binary.Base.Padding = .absent) -> Cardinal? {
            let length = table.length(encoding: UInt(count), padding: padding)
            return length >= UInt(count) ? Cardinal(length) : nil
        }

        @inlinable
        public func encode(_ bytes: some Swift::Collection<Byte>, padding: Binary.Base.Padding = .absent) -> String {
            let length = table.length(encoding: UInt(truncatingIfNeeded: bytes.count), padding: padding)
            return String(unsafeUninitializedCapacity: Int(clamping: length)) { buffer in
                var count = 0
                if let written = unsafe table.write(bytes, into: buffer.baseAddress, room: buffer.count, padding: padding) {
                    count = written
                }
                return count
            }
        }

        @inlinable
        @_lifetime(output: copy output)
        public func encode(
            _ bytes: some Swift::Collection<Byte>,
            into output: inout Swift::OutputSpan<Byte>,
            padding: Binary.Base.Padding = .absent
        ) throws(Binary.Base.Encode.Error) {
            try unsafe Binary.Base.Memory.append(to: &output) { target, room throws(Binary.Base.Encode.Error) in
                guard let count = unsafe table.write(bytes, into: target, room: room, padding: padding) else { throw .full }
                return count
            }
        }

        @inlinable
        @_lifetime(output: copy output)
        public func encode(
            _ bytes: Swift::Span<Byte>,
            into output: inout Swift::OutputSpan<Byte>,
            padding: Binary.Base.Padding = .absent
        ) throws(Binary.Base.Encode.Error) {
            try bytes.withUnsafeBufferPointer { bytes throws(Binary.Base.Encode.Error) in
                try unsafe encode(bytes, into: &output, padding: padding)
            }
        }

        @inlinable
        public func encode(
            _ bytes: some Swift::Collection<Byte>,
            into string: inout String,
            padding: Binary.Base.Padding = .absent
        ) {
            unsafe table.write(bytes, by: table.width.short, padding: padding) { piece, count in
                unsafe string.append(String(decoding: UnsafeBufferPointer(start: piece, count: max(count, 0)), as: UTF8.self))
            }
        }

        @inlinable
        public func encode(
            _ bytes: some Swift::Collection<Byte>,
            padding: Binary.Base.Padding = .absent,
            each body: (Swift::Span<Byte>) -> Void
        ) {
            unsafe table.write(bytes, by: 240, padding: padding) { unsafe Binary.Base.Memory.span(at: $0, $1, body) }
        }
    }

    extension Binary.Base.Alphabet {

        public func capacity(decoding count: Cardinal) -> Cardinal {
            Cardinal(table.capacity(decoding: UInt(count)))
        }

        @inlinable
        public func decode(
            _ text: some Swift::Collection<Byte>,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false }
        ) throws(Binary.Base.Decode.Error) -> [Byte] {
            try table.bytes(of: text, padding: padding, trailing: trailing, skipping: skipping)
        }

        @inlinable
        public func decode(
            _ text: some StringProtocol,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false }
        ) throws(Binary.Base.Decode.Error) -> [Byte] {
            try table.bytes(of: text.utf8, padding: padding, trailing: trailing, skipping: skipping)
        }

        @inlinable
        public func decode(
            _ text: some Swift::Collection<Byte>,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false },
            each body: (Swift::Span<Byte>) -> Void
        ) throws(Binary.Base.Decode.Error) {
            try unsafe table.read(text, padding: padding, trailing: trailing, skipping: skipping) {
                unsafe Binary.Base.Memory.span(at: $0, $1, body)
            }
        }

        @inlinable
        public func decode(
            _ text: some StringProtocol,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false },
            each body: (Swift::Span<Byte>) -> Void
        ) throws(Binary.Base.Decode.Error) {
            try unsafe table.read(text.utf8, padding: padding, trailing: trailing, skipping: skipping) {
                unsafe Binary.Base.Memory.span(at: $0, $1, body)
            }
        }

        @_lifetime(output: copy output)
        public func decode(
            _ text: Swift::Span<Byte>,
            into output: inout Swift::OutputSpan<Byte>,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false }
        ) throws(Binary.Base.Decode.Error) {
            try text.withUnsafeBufferPointer { text throws(Binary.Base.Decode.Error) in
                try unsafe table.read(text, into: &output, padding: padding, trailing: trailing, skipping: skipping)
            }
        }
    }
#endif
