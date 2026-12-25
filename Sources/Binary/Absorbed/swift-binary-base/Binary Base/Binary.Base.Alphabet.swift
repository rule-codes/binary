#if Base
    public import Byte
    public import Cardinal

    extension Binary.Base {

        @frozen public struct Alphabet<let bits: Int>: Hashable {

            @usableFromInline
            let table: Table

            public init(_ symbols: borrowing Span<Byte>, `case`: Sensitivity = .matched) {
                self.table = Table(symbols, bits: bits, case: `case`)
            }
        }
    }

    extension Binary.Base.Alphabet {

        public init(_ symbols: borrowing String, `case`: Binary.Base.Sensitivity = .matched) {
            let units = symbols.utf8Span.span
            self = units.bytes { Self($0, case: `case`) }
        }

        @inlinable
        public var symbols: [Byte] { (0..<(1 << bits)).map(table.symbol(of:)) }

        @inlinable
        public func symbol(of value: UInt8) -> Byte { table.symbol(of: Int(value)) }

        @inlinable
        public func value(of symbol: Byte) -> UInt8? {
            UInt8(exactly: table.entries[Int(symbol.bitPattern)])
        }
    }

    extension Binary.Base.Alphabet {

        public func length(encoding count: Cardinal, pad: Byte? = nil) -> Cardinal {
            guard let count = Int(exactly: count) else { preconditionFailure("more bytes than memory holds") }
            return Cardinal(UInt(table.count(encoding: count, pad: pad)))
        }

        @inlinable
        public func encode(_ bytes: some Swift::Collection<Byte>, pad: Byte? = nil) -> String {
            String(unsafeUninitializedCapacity: table.count(encoding: bytes.count, pad: pad)) { buffer in
                unsafe table.write(bytes, into: UnsafeMutableRawBufferPointer(buffer), pad: pad)
            }
        }

        @inlinable
        @_lifetime(output: copy output)
        public func encode(
            _ bytes: some Swift::Collection<Byte>,
            into output: inout Swift::OutputSpan<Byte>,
            pad: Byte? = nil
        ) {
            unsafe output.withUnsafeMutableBufferPointer { buffer, count in
                count += unsafe table.write(
                    bytes,
                    into: UnsafeMutableRawBufferPointer(rebasing: UnsafeMutableRawBufferPointer(buffer)[count...]),
                    pad: pad
                )
            }
        }

        @inlinable
        @_lifetime(output: copy output)
        public func encode(
            _ bytes: Swift::Span<Byte>,
            into output: inout Swift::OutputSpan<Byte>,
            pad: Byte? = nil
        ) {
            bytes.withUnsafeBufferPointer { unsafe encode($0, into: &output, pad: pad) }
        }

        @inlinable
        public func encode(_ bytes: some Swift::Collection<Byte>, into string: inout String, pad: Byte? = nil) {
            unsafe table.write(bytes, by: table.count(filling: 15), pad: pad) { piece in
                unsafe string.append(String(decoding: piece, as: UTF8.self))
            }
        }

        @inlinable
        public func encode(
            _ bytes: some Swift::Collection<Byte>,
            pad: Byte? = nil,
            each body: (Swift::Span<Byte>) -> Void
        ) {
            unsafe table.write(bytes, by: 240, pad: pad) { piece in
                unsafe body(piece.bindMemory(to: Byte.self).span)
            }
        }
    }

    extension Binary.Base.Alphabet {

        public func capacity(decoding count: Cardinal) -> Cardinal {
            guard let count = Int(exactly: count) else { preconditionFailure("more characters than memory holds") }
            return Cardinal(UInt(table.capacity(decoding: count)))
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
            let raw: (UnsafeRawBufferPointer) -> Void = { unsafe body($0.bindMemory(to: Byte.self).span) }
            if bits == 4, unsafe table.pairs(of: text, padding: padding, each: raw) { return }
            try unsafe table.read(text, padding: padding, trailing: trailing, skipping: skipping, each: raw)
        }

        @inlinable
        public func decode(
            _ text: some StringProtocol,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false },
            each body: (Swift::Span<Byte>) -> Void
        ) throws(Binary.Base.Decode.Error) {
            let raw: (UnsafeRawBufferPointer) -> Void = { unsafe body($0.bindMemory(to: Byte.self).span) }
            if bits == 4, unsafe table.pairs(of: text.utf8, padding: padding, each: raw) { return }
            try unsafe table.read(text.utf8, padding: padding, trailing: trailing, skipping: skipping, each: raw)
        }

        @_lifetime(output: copy output)
        public func decode(
            _ text: Swift::Span<Byte>,
            into output: inout Swift::OutputSpan<Byte>,
            padding: Binary.Base.Padding = .absent,
            trailing: Binary.Base.Trailing = .zero,
            skipping: (Byte) -> Bool = { _ in false }
        ) throws(Binary.Base.Decode.Error) {
            var decoder = Binary.Base.Decoder(table: table, padding: padding, trailing: trailing)
            unsafe output.withUnsafeMutableBufferPointer { buffer, count in
                text.withUnsafeBufferPointer { text in
                    let free = unsafe UnsafeMutableRawBufferPointer(
                        rebasing: UnsafeMutableRawBufferPointer(buffer)[count...]
                    )
                    unsafe decoder.read(UnsafeRawBufferPointer(text), into: free, table: table, skipping: skipping)
                    unsafe decoder.finish(into: free)
                    if decoder.failure == nil { count += decoder.filled }
                }
            }
            if let failure = decoder.failure { throw failure }
        }
    }
#endif
