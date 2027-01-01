#if Base
    import Byte
    import CPU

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
            values: Binary.Base.Values
        ) -> (read: Int, written: Int) {
            var offset = 0
            var written = 0

            @inline(__always)
            func word(_ values: UInt64) -> UInt64 {
                let width = UInt64(truncatingIfNeeded: bits)
                var packed = values.byteSwapped
                packed = (packed & 0xFF00_FF00_FF00_FF00) &>> (8 &- width) | (packed & 0x00FF_00FF_00FF_00FF)
                packed = (packed & 0xFFFF_0000_FFFF_0000) &>> (16 &- 2 &* width) | (packed & 0x0000_FFFF_0000_FFFF)
                packed = (packed &>> 32) &<< (4 &* width) | (packed & 0xFFFF_FFFF)
                return packed &<< shift(8)
            }

            var rounds = room < stride ? 0 : min(length / 8, (room &- stride) / max(bits, 1) &+ 1)
            while rounds > 0 {
                let symbols = unsafe UInt64(
                    littleEndian: UnsafeRawPointer(source + offset).loadUnaligned(as: UInt64.self)
                )
                let (found, invalid) = values(symbols)
                guard CPU.Secret.release(invalid) == 0 else { break }
                let word = word(found)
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
                var symbols: UInt64 = 0
                var index = 0
                while index < characters {
                    symbols |= unsafe UInt64(source[offset &+ index]) &<< UInt64(truncatingIfNeeded: 8 &* index)
                    index &+= 1
                }
                let taken = UInt64.max &>> UInt64(truncatingIfNeeded: 64 &- 8 &* characters)
                let (found, invalid) = values(symbols)
                guard CPU.Secret.release(invalid & taken) == 0 else { break }
                let word = word(found & taken)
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
