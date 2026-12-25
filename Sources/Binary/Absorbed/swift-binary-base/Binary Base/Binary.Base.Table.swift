#if Base
    import Byte

    extension Binary.Base {

        @frozen
        @usableFromInline
        struct Table: Hashable {

            @usableFromInline
            let entries: [UInt32]

            @usableFromInline
            let width: Width

            init(_ symbols: borrowing Span<Byte>, bits: Int, `case`: Sensitivity) {
                self.width = Width(bits: bits)
                precondition(symbols.count == 1 << bits, "an alphabet has one symbol for each value")
                var entries = [UInt32](repeating: .max, count: Self.values + 64 / 4)
                func read(_ symbol: UInt8, as value: Int) {
                    precondition(entries[Int(symbol)] == .max, "the symbols of an alphabet are distinct")
                    for place in 0..<4 { entries[place * 256 + Int(symbol)] = UInt32(value) << UInt32(bits * place) }
                }
                for value in symbols.indices {
                    let symbol = symbols[value].bitPattern
                    entries.withUnsafeMutableBytes { unsafe $0[4 * Self.values + value] = symbol }
                    read(symbol, as: value)
                    switch (`case`, symbol) {
                    case (.ignored, 0x41...0x5A): read(symbol + 32, as: value)
                    case (.ignored, 0x61...0x7A): read(symbol - 32, as: value)
                    default: break
                    }
                }
                self.entries = entries
            }
        }
    }

    extension Binary.Base.Table {

        @usableFromInline
        static var values: Int { 4 * 256 }

        @usableFromInline
        func isSymbol(_ byte: Byte) -> Bool { entries[Int(byte.bitPattern)] != .max }

        @usableFromInline
        func symbol(of value: Int) -> Byte {
            precondition(value < 1 << width.bits, "no symbol stands for this value")
            return entries.withUnsafeBytes { unsafe Byte(bitPattern: $0[4 * Self.values + value]) }
        }
    }

    extension Binary.Base.Table {

        @usableFromInline
        func count(encoding count: Int, pad: Byte?) -> Int {
            let width = width
            let (groups, rest) = count.quotientAndRemainder(dividingBy: width.bytes)
            return pad == nil
                ? groups * width.characters + (rest * 8 + width.bits - 1) / width.bits
                : (groups + (rest == 0 ? 0 : 1)) * width.characters
        }

        @usableFromInline
        func count(filling characters: Int) -> Int {
            characters / width.characters * width.bytes
        }

        @usableFromInline
        func capacity(decoding count: Int) -> Int {
            let (words, rest) = count.quotientAndRemainder(dividingBy: 8)
            return words * width.bits + rest * width.bits / 8
        }

        @usableFromInline
        func write(
            _ input: UnsafeRawBufferPointer,
            into output: UnsafeMutableRawBufferPointer,
            pad: Byte?
        ) -> Int {
            let count = count(encoding: input.count, pad: pad)
            precondition(count <= output.count)
            if let pad { precondition(!isSymbol(pad), "a pad is no symbol of the alphabet") }
            guard count > 0, let source = input.baseAddress, let target = output.baseAddress else { return 0 }
            var written = entries.withUnsafeBytes { entries in
                guard let entries = entries.baseAddress else { return 0 }
                let symbols = unsafe entries + 4 * Self.values
                return switch width {
                case .sextet:
                    unsafe Binary.Base.Group<6>.write(source, input.count, into: target, symbols: symbols)

                case .quartet:
                    unsafe Binary.Base.Group<4>.write(source, input.count, into: target, symbols: symbols)

                case .quintet:
                    unsafe Binary.Base.Group<5>.write(source, input.count, into: target, symbols: symbols)
                }
            }
            guard let pad else { return count }
            while written < count {
                unsafe output[written] = pad.bitPattern
                written += 1
            }
            return count
        }
    }

    extension Binary.Base.Table {

        @inlinable
        static func pieces<Elements: Swift::Collection>(
            of elements: Elements,
            _ body: (UnsafeRawBufferPointer) -> Void
        ) {
            let whole: Void? = elements.withContiguousStorageIfAvailable { unsafe body(UnsafeRawBufferPointer($0)) }
            guard whole == nil else { return }
            withUnsafeTemporaryAllocation(of: Elements.Element.self, capacity: 240) { buffer in
                var count = 0
                for element in elements {
                    unsafe buffer.initializeElement(at: count, to: element)
                    count += 1
                    if count == buffer.count {
                        unsafe body(UnsafeRawBufferPointer(buffer))
                        count = 0
                    }
                }
                unsafe body(UnsafeRawBufferPointer(rebasing: UnsafeRawBufferPointer(buffer)[..<count]))
            }
        }

        @inlinable
        func write(
            _ bytes: some Swift::Collection<Byte>,
            into output: UnsafeMutableRawBufferPointer,
            pad: Byte?
        ) -> Int {
            var count = 0
            unsafe Self.pieces(of: bytes) { piece in
                count += unsafe write(
                    piece,
                    into: UnsafeMutableRawBufferPointer(rebasing: output[count...]),
                    pad: pad
                )
            }
            return count
        }

        @inlinable
        func write(
            _ bytes: some Swift::Collection<Byte>,
            by size: Int,
            pad: Byte?,
            each body: (UnsafeRawBufferPointer) -> Void
        ) {
            withUnsafeTemporaryAllocation(byteCount: 480, alignment: 1) { output in
                unsafe Self.pieces(of: bytes) { piece in
                    var start = 0
                    while start < piece.count {
                        let end = min(start + size, piece.count)
                        let part = unsafe UnsafeRawBufferPointer(rebasing: piece[start..<end])
                        let count = unsafe write(part, into: output, pad: pad)
                        unsafe body(UnsafeRawBufferPointer(rebasing: output[..<count]))
                        start = end
                    }
                }
            }
        }

        @inlinable
        func bytes(
            of text: some Swift::Collection,
            padding: Binary.Base.Padding,
            trailing: Binary.Base.Trailing,
            skipping: (Byte) -> Bool
        ) throws(Binary.Base.Decode.Error) -> [Byte] {
            var failure: Binary.Base.Decode.Error?
            let bytes = unsafe [Byte](unsafeUninitializedCapacity: capacity(decoding: text.count)) { buffer, count in
                let output = UnsafeMutableRawBufferPointer(buffer)
                if let filled = unsafe pairs(of: text, into: output, padding: padding) {
                    count = filled
                    return
                }
                var decoder = Binary.Base.Decoder(table: self, padding: padding, trailing: trailing)
                unsafe Self.pieces(of: text) { piece in
                    unsafe decoder.read(piece, into: output, table: self, skipping: skipping)
                }
                unsafe decoder.finish(into: output)
                count = decoder.filled
                failure = decoder.failure
            }
            if let failure { throw failure }
            return bytes
        }

        @inlinable
        func read(
            _ text: some Swift::Collection,
            padding: Binary.Base.Padding,
            trailing: Binary.Base.Trailing,
            skipping: (Byte) -> Bool,
            each body: (UnsafeRawBufferPointer) -> Void
        ) throws(Binary.Base.Decode.Error) {
            var decoder = Binary.Base.Decoder(table: self, padding: padding, trailing: trailing)
            withUnsafeTemporaryAllocation(byteCount: 256, alignment: 1) { output in
                unsafe Self.pieces(of: text) { piece in
                    var start = 0
                    while start < piece.count, decoder.failure == nil {
                        let end = min(start + 240, piece.count)
                        let part = unsafe UnsafeRawBufferPointer(rebasing: piece[start..<end])
                        unsafe decoder.read(part, into: output, table: self, skipping: skipping)
                        unsafe body(UnsafeRawBufferPointer(rebasing: output[..<decoder.filled]))
                        decoder.filled = 0
                        start = end
                    }
                }
                unsafe decoder.finish(into: output)
                unsafe body(UnsafeRawBufferPointer(rebasing: output[..<decoder.filled]))
            }
            if let failure = decoder.failure { throw failure }
        }
    }

    extension Binary.Base.Table {

        @inlinable
        func pairs(
            of text: some Swift::Collection,
            into output: UnsafeMutableRawBufferPointer,
            padding: Binary.Base.Padding
        ) -> Int? {
            guard width == .quartet, padding == .absent else { return nil }
            let whole = text.withContiguousStorageIfAvailable { text in
                unsafe pairs(of: UnsafeRawBufferPointer(text), into: output)
            }
            guard let whole else { return nil }
            return whole
        }

        @inlinable
        func pairs(
            of text: some Swift::Collection,
            padding: Binary.Base.Padding,
            each body: (UnsafeRawBufferPointer) -> Void
        ) -> Bool {
            guard text.count <= 240 else { return false }
            return withUnsafeTemporaryAllocation(byteCount: 120, alignment: 1) { output in
                guard let filled = unsafe pairs(of: text, into: output, padding: padding) else { return false }
                unsafe body(UnsafeRawBufferPointer(rebasing: output[..<filled]))
                return true
            }
        }

        @usableFromInline
        func pairs(of text: UnsafeRawBufferPointer, into output: UnsafeMutableRawBufferPointer) -> Int? {
            guard text.count.isMultiple(of: 2), let source = text.baseAddress else { return nil }
            return entries.withUnsafeBufferPointer { entries in
                guard let table = entries.baseAddress else { return nil }
                var filled = 0
                let read = unsafe Binary.Base.Group<4>.read(source, text.count, into: output, &filled, table: table)
                return read == text.count ? filled : nil
            }
        }
    }
#endif
