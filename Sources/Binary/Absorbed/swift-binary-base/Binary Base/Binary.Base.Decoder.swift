#if Base
    import Byte
    import CPU
    import Cardinal
    import Ordinal

    extension Binary.Base {

        @usableFromInline
        struct Decoder {

            let width: Table.Width

            let pad: UInt8

            let padding: Padding

            let trailing: Trailing

            var word: UInt64 = 0

            var values = 0

            var pads = 0

            var ended = false

            var position: UInt = 0

            var last: (code: UInt8, position: UInt) = (0, 0)

            @usableFromInline
            var filled = 0

            @usableFromInline
            var failure: Decode.Error?

            @usableFromInline
            init(table: borrowing Table, padding: Padding, trailing: Trailing) {
                self.width = table.width
                self.pad = table.pad.bitPattern
                self.padding = padding
                self.trailing = trailing
            }
        }
    }

    extension Binary.Base.Decoder {

        @usableFromInline
        mutating func read(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>?,
            room: Int,
            table: borrowing Binary.Base.Table,
            skipping: (Byte) -> Bool
        ) {
            var offset = 0
            while offset < length, failure == nil {
                if values == 0, !ended {
                    let (read, written) = unsafe table.groups(
                        source + offset,
                        length &- offset,
                        into: target.map { unsafe $0 + filled },
                        room: room &- filled
                    )
                    position &+= UInt(truncatingIfNeeded: read)
                    offset &+= read
                    filled &+= written
                }
                let gathered = unsafe gather(source + offset, length &- offset, into: target, room: room, table: table)
                offset &+= gathered
                if offset == length || gathered > 0 && values == 0 { continue }
                offset &+= unsafe close(source + offset, length &- offset, into: target, room: room, skipping: skipping)
            }
        }

        @usableFromInline
        mutating func finish(into target: UnsafeMutablePointer<UInt8>?, room: Int) {
            guard failure == nil, values > 0 else { return }
            guard pads == 0, padding != .required, isWhole else {
                failure = .length(Cardinal(position))
                return
            }
            guard !hasTrailingBits else { return refuse(last.code, at: last.position) }
            unsafe emit(into: target, room: room)
        }
    }

    extension Binary.Base.Decoder {

        private var isWhole: Bool { values > 0 && values &* width.bits % 8 < width.bits }

        private var hasTrailingBits: Bool {
            trailing == .zero
                && CPU.Secret.release(word &<< UInt64(truncatingIfNeeded: values &* width.bits / 8 &* 8)) != 0
        }

        private mutating func refuse(_ code: UInt8, at position: UInt) {
            failure = .character(Byte(bitPattern: code), at: Ordinal(position))
        }

        private mutating func gather(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>?,
            room: Int,
            table: borrowing Binary.Base.Table
        ) -> Int {
            guard pads == 0, !ended else { return 0 }
            let bits = width.bits
            let count = min(length, width.characters &- values)
            var read = 0
            while read < count {
                let code = unsafe source[read]
                let value = table.value(of: code)
                guard CPU.Secret.release(value &>> 31) == 0 else { break }
                values &+= 1
                word |= UInt64(value) &<< UInt64(truncatingIfNeeded: 64 &- bits &* values)
                last = (code, position)
                position &+= 1
                read &+= 1
            }
            if values == width.characters { unsafe emit(into: target, room: room) }
            return read
        }

        private mutating func close(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>?,
            room: Int,
            skipping: (Byte) -> Bool
        ) -> Int {
            let code = CPU.Secret.release(unsafe source[0])
            guard padding != .absent, code == pad, !ended, isWhole else {
                if !skipping(Byte(bitPattern: code)) { refuse(code, at: position) }
                position &+= 1
                return 1
            }
            guard !hasTrailingBits else {
                refuse(last.code, at: last.position)
                return 0
            }
            let count = min(length, width.characters &- values &- pads)
            var read = 0
            while read < count, CPU.Secret.release(unsafe source[read]) == code { read &+= 1 }
            pads &+= read
            position &+= UInt(truncatingIfNeeded: read)
            if values &+ pads == width.characters {
                unsafe emit(into: target, room: room)
                ended = true
            }
            return read
        }

        private mutating func emit(into target: UnsafeMutablePointer<UInt8>?, room: Int) {
            let count = values &* width.bits / 8
            guard let target = unsafe target, count <= room &- filled else {
                failure = .full
                return
            }
            var place = 0
            while place < count {
                unsafe target[filled &+ place] = UInt8(truncatingIfNeeded: word &>> UInt64(truncatingIfNeeded: 56 &- 8 &* place))
                place &+= 1
            }
            filled &+= count
            word = 0
            values = 0
            pads = 0
        }
    }
#endif
