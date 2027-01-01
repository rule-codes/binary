#if Base
    extension Binary.Base {

        @safe
        struct Values {

            let runs: UnsafePointer<UInt32>

            let count: Int
        }
    }

    extension Binary.Base.Values {

        static func run(from first: UInt8, through last: UInt8, adding delta: UInt8) -> UInt32 {
            UInt32(first) | UInt32(last) &<< 8 | UInt32(delta) &<< 16
        }

        @inline(__always)
        func callAsFunction(_ symbols: UInt64) -> (values: UInt64, invalid: UInt64) {
            let ones: UInt64 = 0x0101_0101_0101_0101
            let tops: UInt64 = 0x8080_8080_8080_8080

            let low = symbols & ~tops
            var values: UInt64 = 0
            var valid: UInt64 = 0
            var index = 0
            while index < count {
                let run = unsafe runs[index]
                let first = UInt64(truncatingIfNeeded: run & 0x7F)
                let last = UInt64(truncatingIfNeeded: run &>> 8 & 0x7F)
                let half = UInt64(truncatingIfNeeded: run & 0x80)
                let delta = UInt64(truncatingIfNeeded: run &>> 16 & 0xFF) &* ones
                let reached = low &+ (128 &- first) &* ones
                let passed = low &+ (127 &- last) &* ones
                let inside = reached & ~passed & ~(symbols ^ half &* ones) & tops
                let mask = inside | (inside &- (inside &>> 7))
                values |= ((low &+ (delta & ~tops)) ^ ((symbols ^ delta) & tops)) & mask
                valid |= mask
                index &+= 1
            }
            return (values, ~valid)
        }
    }
#endif
