#if Base
    import Byte

    extension Binary.Base {

        enum Group<let bits: Int> {}
    }

    extension Binary.Base.Group {

        @inline(__always)
        static var characters: Int {
            switch bits {
            case 4: 2
            case 5: 8
            default: 4
            }
        }

        @inline(__always)
        static var bytes: Int {
            switch bits {
            case 4: 1
            case 5: 5
            default: 3
            }
        }

        @inline(__always)
        static var stride: Int { bits == 4 ? 4 : 8 }

        @inline(__always)
        static func shift(_ count: Int) -> UInt64 { UInt64(truncatingIfNeeded: 64 &- bits &* count) }
    }

    extension Binary.Base.Group {

        static func write(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>,
            runs: Binary.Base.Runs
        ) -> Int {
            @inline(__always)
            func value(_ word: UInt64, _ place: Int) -> UInt64 {
                (word &>> shift(place &+ 1)) & (1 &<< bits &- 1)
            }

            var read = 0
            var written = 0
            while length &- read >= stride {
                let word =
                    bits == 4
                    ? unsafe UInt64(Binary.Base.Memory.load(source + read, as: UInt32.self)) &<< 32
                    : unsafe Binary.Base.Memory.load(source + read, as: UInt64.self)
                let low = value(word, 0) | value(word, 1) &<< 8 | value(word, 2) &<< 16 | value(word, 3) &<< 24
                let high = value(word, 4) &<< 32 | value(word, 5) &<< 40 | value(word, 6) &<< 48 | value(word, 7) &<< 56
                unsafe UnsafeMutableRawPointer(target + written)
                    .storeBytes(of: runs.symbols(low | high).littleEndian, as: UInt64.self)
                read &+= bits
                written &+= 8
            }
            while read < length {
                let taken = min(bytes, length &- read)
                var word: UInt64 = 0
                var place = 0
                while place < taken {
                    word = unsafe word &<< 8 | UInt64(source[read &+ place])
                    place &+= 1
                }
                var left = taken &* 8
                word &<<= UInt64(truncatingIfNeeded: 64 &- left)
                while left > 0 {
                    unsafe target[written] = UInt8(truncatingIfNeeded: runs.symbols(value(word, 0)))
                    word &<<= UInt64(truncatingIfNeeded: bits)
                    left &-= bits
                    written &+= 1
                }
                read &+= taken
            }
            return written
        }

        static func read(
            _ source: UnsafePointer<UInt8>,
            _ length: Int,
            into target: UnsafeMutablePointer<UInt8>,
            room: Int,
            values: UnsafePointer<UInt32>
        ) -> (read: Int, written: Int) {
            var offset = 0
            var written = 0

            @inline(__always)
            func value(_ place: Int, _ lane: Int) -> UInt32 {
                unsafe values[256 &* lane &+ Int(source[offset &+ place])]
            }

            @inline(__always)
            func word(_ high: UInt32, _ low: UInt32) -> UInt64 {
                (UInt64(high) &<< UInt64(truncatingIfNeeded: 4 &* bits) | UInt64(low)) &<< shift(8)
            }

            var rounds = room < stride ? 0 : min(length / 8, (room &- stride) / max(bits, 1) &+ 1)
            while rounds > 0 {
                let high = value(0, 3) | value(1, 2) | value(2, 1) | value(3, 0)
                let low = value(4, 3) | value(5, 2) | value(6, 1) | value(7, 0)
                guard high | low != .max else { break }
                let word = word(high, low)
                if bits == 4 {
                    unsafe Binary.Base.Memory.store(UInt32(truncatingIfNeeded: word &>> 32), at: target + written)
                } else {
                    unsafe Binary.Base.Memory.store(word, at: target + written)
                }
                rounds &-= 1
                offset &+= 8
                written &+= bits
            }
            while length &- offset >= characters, room &- written >= bytes {
                let high = characters == 2 ? value(0, 3) | value(1, 2) : value(0, 3) | value(1, 2) | value(2, 1) | value(3, 0)
                let low = characters == 8 ? value(4, 3) | value(5, 2) | value(6, 1) | value(7, 0) : 0
                guard high | low != .max else { break }
                let word = word(high, low)
                var place = 0
                while place < bytes {
                    unsafe target[written &+ place] = UInt8(truncatingIfNeeded: word &>> UInt64(truncatingIfNeeded: 56 &- 8 &* place))
                    place &+= 1
                }
                offset &+= characters
                written &+= bytes
            }
            return (offset, written)
        }
    }
#endif
