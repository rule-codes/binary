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

            @usableFromInline
            let pad: Byte

            let steps: Int

            init?(_ symbols: borrowing Span<Byte>, bits: Int, `case`: Sensitivity, pad: Byte) {
                guard let width = Width(bits: bits), symbols.count == width.radix else { return nil }
                var values = InlineArray<256, UInt8>(repeating: .max)
                for value in symbols.indices {
                    let symbol = symbols[value].bitPattern
                    guard values[Int(symbol)] == .max else { return nil }
                    values[Int(symbol)] = UInt8(truncatingIfNeeded: value)
                    if let twin = `case`.twin(of: symbol) { values[Int(twin)] = UInt8(truncatingIfNeeded: value) }
                }
                guard values[Int(pad.bitPattern)] == .max else { return nil }
                var entries: [UInt32] = []
                entries.reserveCapacity(width.radix &* 3)
                for value in symbols.indices { entries.append(UInt32(symbols[value].bitPattern)) }
                var offset: UInt8 = 0
                var steps = 0
                for value in symbols.indices {
                    let next = symbols[value].bitPattern &- UInt8(truncatingIfNeeded: value)
                    if value > 0, next != offset {
                        entries.append(Binary.Base.Runs.step(from: value, adding: next &- offset))
                        steps += 1
                    }
                    offset = next
                }
                var first = 0
                for code in 0..<256 where values[code] != .max {
                    let delta = values[code] &- UInt8(truncatingIfNeeded: code)
                    if code & 0x7F == 0 || values[code - 1] == .max || values[code - 1] &- UInt8(truncatingIfNeeded: code - 1) != delta {
                        first = code
                    }
                    if code & 0x7F == 0x7F || values[code + 1] == .max || values[code + 1] &- UInt8(truncatingIfNeeded: code + 1) != delta {
                        entries.append(
                            Binary.Base.Values.run(
                                from: UInt8(truncatingIfNeeded: first),
                                through: UInt8(truncatingIfNeeded: code),
                                adding: delta
                            )
                        )
                    }
                }
                self.entries = entries
                self.steps = steps
                self.width = width
                self.pad = pad
            }
        }
    }

    extension Binary.Base.Table {

        @inlinable
        var symbols: [Byte] {
            entries[0..<width.radix].map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0)) }
        }

        @inlinable
        func symbol(of value: UInt8) -> Byte? {
            Int(value) < width.radix ? Byte(bitPattern: UInt8(truncatingIfNeeded: entries[Int(value)])) : nil
        }

        @usableFromInline
        func value(of code: UInt8) -> UInt32 {
            entries.withUnsafeBufferPointer { entries in
                guard let entries = entries.baseAddress else { return .max }
                let (found, invalid) = unsafe values(in: entries)(UInt64(code))
                let refused = UInt32(truncatingIfNeeded: invalid & 0xFF)
                return UInt32(truncatingIfNeeded: found & 0xFF) | refused &* 0x0101_0101
            }
        }

        @inline(__always)
        func values(in entries: UnsafePointer<UInt32>) -> Binary.Base.Values {
            unsafe Binary.Base.Values(
                runs: entries + width.radix + steps,
                count: self.entries.count - width.radix - steps
            )
        }
    }

    extension Binary.Base.Table {

        @usableFromInline
        func length(encoding count: UInt, padding: Binary.Base.Padding) -> UInt {
            let (groups, tail): (UInt, UInt) =
                switch width {
                case .quartet: (count, 0)
                case .quintet: (count / 5, (count % 5 &* 8 &+ 4) / 5)
                case .sextet: (count / 3, (count % 3 &* 8 &+ 5) / 6)
                }
            let characters = UInt(truncatingIfNeeded: width.characters)
            return groups &* characters &+ (padding == .required && tail > 0 ? characters : tail)
        }

        @usableFromInline
        func capacity(decoding count: UInt) -> UInt {
            let bits = UInt(truncatingIfNeeded: width.bits)
            return count / 8 &* bits &+ count % 8 &* bits / 8
        }

        @usableFromInline
        func write(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>?,
            room: Int,
            padding: Binary.Base.Padding
        ) -> Int? {
            let count = Int(clamping: self.length(encoding: UInt(truncatingIfNeeded: length), padding: padding))
            return entries.withUnsafeBufferPointer { entries in
                guard let target = unsafe target, let entries = entries.baseAddress, count <= room else {
                    return count == 0 ? 0 : nil
                }
                let runs = unsafe Binary.Base.Runs(
                    first: Byte(bitPattern: UInt8(truncatingIfNeeded: entries[0])),
                    steps: entries + width.radix,
                    count: self.steps
                )
                var written =
                    switch width {
                    case .sextet: unsafe Binary.Base.Group<6>.write(source, length, into: target, runs: runs)
                    case .quartet: unsafe Binary.Base.Group<4>.write(source, length, into: target, runs: runs)
                    case .quintet: unsafe Binary.Base.Group<5>.write(source, length, into: target, runs: runs)
                    }
                while written < count {
                    unsafe target[written] = pad.bitPattern
                    written &+= 1
                }
                return count
            }
        }
    }

    extension Binary.Base.Table {

        @inlinable
        func write(
            _ bytes: some Swift::Collection<Byte>,
            into target: UnsafeMutablePointer<UInt8>?,
            room: Int,
            padding: Binary.Base.Padding
        ) -> Int? {
            var filled = 0
            var fits = true
            unsafe Binary.Base.Memory.pieces(of: bytes) { piece, length in
                let rest = unsafe target.map { unsafe $0 + filled }
                if let count = unsafe write(piece, length, into: rest, room: room &- filled, padding: padding) {
                    filled &+= count
                } else {
                    fits = false
                }
            }
            return fits ? filled : nil
        }

        @inlinable
        func write(
            _ bytes: some Swift::Collection<Byte>,
            by size: Int,
            padding: Binary.Base.Padding,
            each body: (UnsafePointer<UInt8>, Int) -> Void
        ) {
            unsafe Binary.Base.Memory.scratch { output in
                unsafe Binary.Base.Memory.pieces(of: bytes) { piece, length in
                    var start = 0
                    while start < length {
                        let part = min(size, length &- start)
                        if let count = unsafe write(piece + start, part, into: output, room: 480, padding: padding) {
                            unsafe body(output, count)
                        }
                        start &+= part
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
            let capacity = capacity(decoding: UInt(truncatingIfNeeded: text.count))
            return try [Byte](capacity: max(0, Int(clamping: capacity))) { output throws(Binary.Base.Decode.Error) in
                try read(text, into: &output, padding: padding, trailing: trailing, skipping: skipping)
            }
        }

        @inlinable
        @_lifetime(output: copy output)
        func read(
            _ text: some Swift::Collection,
            into output: inout Swift::OutputSpan<Byte>,
            padding: Binary.Base.Padding,
            trailing: Binary.Base.Trailing,
            skipping: (Byte) -> Bool
        ) throws(Binary.Base.Decode.Error) {
            try unsafe Binary.Base.Memory.append(to: &output) { target, room throws(Binary.Base.Decode.Error) in
                if let filled = unsafe pairs(of: text, into: target, room: room) { return filled }
                var decoder = Binary.Base.Decoder(table: self, padding: padding, trailing: trailing)
                unsafe Binary.Base.Memory.pieces(of: text) { piece, length in
                    unsafe decoder.read(piece, length, into: target, room: room, table: self, skipping: skipping)
                }
                unsafe decoder.finish(into: target, room: room)
                if let failure = decoder.failure { throw failure }
                return decoder.filled
            }
        }

        @inlinable
        func read(
            _ text: some Swift::Collection,
            padding: Binary.Base.Padding,
            trailing: Binary.Base.Trailing,
            skipping: (Byte) -> Bool,
            each body: (UnsafePointer<UInt8>, Int) -> Void
        ) throws(Binary.Base.Decode.Error) {
            var failure: Binary.Base.Decode.Error?
            unsafe Binary.Base.Memory.scratch { output in
                if let filled = unsafe pairs(of: text, into: output, room: 480) { return unsafe body(output, filled) }
                var decoder = Binary.Base.Decoder(table: self, padding: padding, trailing: trailing)
                unsafe Binary.Base.Memory.pieces(of: text) { piece, length in
                    var start = 0
                    while start < length, decoder.failure == nil {
                        let part = min(240, length &- start)
                        unsafe decoder.read(piece + start, part, into: output, room: 480, table: self, skipping: skipping)
                        unsafe body(output, decoder.filled)
                        decoder.filled = 0
                        start &+= part
                    }
                }
                unsafe decoder.finish(into: output, room: 480)
                unsafe body(output, decoder.filled)
                failure = decoder.failure
            }
            if let failure { throw failure }
        }

        @inlinable
        func pairs(of text: some Swift::Collection, into target: UnsafeMutablePointer<UInt8>?, room: Int) -> Int? {
            guard width == .quartet else { return nil }
            return text.withContiguousStorageIfAvailable { text in
                guard let start = text.baseAddress, text.count / 2 <= room else { return nil }
                return unsafe pairs(Binary.Base.Memory.octets(at: start), text.count, into: target, room: room)
            }.flatMap { $0 }
        }

        @usableFromInline
        func pairs(_ source: UnsafePointer<UInt8>, _ length: Int, into target: UnsafeMutablePointer<UInt8>?, room: Int) -> Int? {
            let (read, written) = unsafe groups(source, length, into: target, room: room)
            return read == length ? written : nil
        }

        @inline(__always)
        func groups(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>?,
            room: Int
        ) -> (read: Int, written: Int) {
            entries.withUnsafeBufferPointer { entries in
                guard let entries = entries.baseAddress, let target = unsafe target else { return (0, 0) }
                let values = unsafe values(in: entries)
                return switch width {
                case .sextet: unsafe Binary.Base.Group<6>.read(source, length, into: target, room: room, values: values)
                case .quartet: unsafe Binary.Base.Group<4>.read(source, length, into: target, room: room, values: values)
                case .quintet: unsafe Binary.Base.Group<5>.read(source, length, into: target, room: room, values: values)
                }
            }
        }
    }
#endif
