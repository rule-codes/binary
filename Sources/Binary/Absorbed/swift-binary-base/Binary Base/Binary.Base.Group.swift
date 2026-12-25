#if Base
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
        static var bytes: Int { characters * bits / 8 }

        @inline(__always)
        static var stride: Int { bits == 4 ? 4 : 8 }

        @inline(__always)
        static func characters(for bytes: Int) -> Int { (bytes * 8 + bits - 1) / bits }
    }

    extension Binary.Base.Group {

        static func write(
            _ source: UnsafeRawPointer,
            _ length: Int,
            into target: UnsafeMutableRawPointer,
            symbols: UnsafeRawPointer
        ) -> Int {
            @inline(__always)
            func put(_ word: UInt64, _ place: Int, at position: Int) {
                let value = (word &>> UInt64(64 - bits * (place + 1))) & (1 << UInt64(bits) - 1)
                let symbol = unsafe symbols.load(fromByteOffset: Int(truncatingIfNeeded: value), as: UInt8.self)
                unsafe target.storeBytes(of: symbol, toByteOffset: position &+ place, as: UInt8.self)
            }

            var read = 0
            var written = 0
            while length &- read >= stride {
                let word =
                    bits == 4
                    ? unsafe UInt64(UInt32(bigEndian: source.loadUnaligned(fromByteOffset: read, as: UInt32.self))) &<< 32
                    : unsafe UInt64(bigEndian: source.loadUnaligned(fromByteOffset: read, as: UInt64.self))
                put(word, 0, at: written)
                put(word, 1, at: written)
                put(word, 2, at: written)
                put(word, 3, at: written)
                put(word, 4, at: written)
                put(word, 5, at: written)
                put(word, 6, at: written)
                put(word, 7, at: written)
                read &+= bits
                written &+= 8
            }
            while read < length {
                let taken = min(bytes, length &- read)
                var word: UInt64 = 0
                for place in 0..<taken {
                    word |= unsafe UInt64(source.load(fromByteOffset: read &+ place, as: UInt8.self)) &<< UInt64(56 - 8 * place)
                }
                let characters = characters(for: taken)
                for place in 0..<characters { put(word, place, at: written) }
                read &+= taken
                written &+= characters
            }
            return written
        }

        static func read(
            _ source: UnsafeRawPointer,
            _ length: Int,
            into output: UnsafeMutableRawBufferPointer,
            _ filled: inout Int,
            table: UnsafePointer<UInt32>
        ) -> Int {
            guard let target = output.baseAddress else { return 0 }
            var offset = 0
            var written = filled

            @inline(__always)
            func value(_ place: Int) -> UInt32 {
                let code = unsafe source.load(fromByteOffset: offset &+ place, as: UInt8.self)
                return unsafe table[(3 - place % 4) * 256 + Int(code)]
            }

            @inline(__always)
            func word(_ high: UInt32, _ low: UInt32) -> UInt64 {
                (UInt64(high) &<< UInt64(4 * bits) | UInt64(low)) &<< UInt64(64 - 8 * bits)
            }

            let room = output.count &- written
            for _ in 0..<(room < stride ? 0 : min(length / 8, (room &- stride) / bits &+ 1)) {
                let high = value(0) | value(1) | value(2) | value(3)
                let low = value(4) | value(5) | value(6) | value(7)
                guard high | low < 1 << UInt32(4 * bits) else { break }
                let word = word(high, low)
                if bits == 4 {
                    let bytes = UInt32(truncatingIfNeeded: word &>> 32).bigEndian
                    unsafe target.storeBytes(of: bytes, toByteOffset: written, as: UInt32.self)
                } else {
                    unsafe target.storeBytes(of: word.bigEndian, toByteOffset: written, as: UInt64.self)
                }
                offset &+= 8
                written &+= bits
            }
            while length &- offset >= characters, output.count &- written >= bytes {
                let high = characters == 2 ? value(0) | value(1) : value(0) | value(1) | value(2) | value(3)
                let low = characters == 8 ? value(4) | value(5) | value(6) | value(7) : 0
                guard high | low < 1 << UInt32(4 * bits) else { break }
                let word = word(high, low)
                for place in 0..<bytes {
                    let byte = UInt8(truncatingIfNeeded: word &>> UInt64(56 - 8 * place))
                    unsafe target.storeBytes(of: byte, toByteOffset: written &+ place, as: UInt8.self)
                }
                offset &+= characters
                written &+= bytes
            }
            filled = written
            return offset
        }
    }
#endif
