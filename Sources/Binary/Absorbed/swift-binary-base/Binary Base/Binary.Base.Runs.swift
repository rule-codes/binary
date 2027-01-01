#if Base
    import Byte

    extension Binary.Base {

        @safe
        struct Runs {

            let first: Byte

            let steps: UnsafePointer<UInt32>

            let count: Int
        }
    }

    extension Binary.Base.Runs {

        static func step(from value: Int, adding delta: UInt8) -> UInt32 {
            UInt32(truncatingIfNeeded: value) | UInt32(delta) &<< 8
        }

        @inline(__always)
        func symbols(_ values: UInt64) -> UInt64 {
            let ones: UInt64 = 0x0101_0101_0101_0101
            let tops: UInt64 = 0x8080_8080_8080_8080

            @inline(__always)
            func sum(_ left: UInt64, _ right: UInt64) -> UInt64 {
                ((left & ~tops) &+ (right & ~tops)) ^ ((left ^ right) & tops)
            }

            var symbols = sum(values, UInt64(first.bitPattern) &* ones)
            var index = 0
            while index < count {
                let step = unsafe steps[index]
                let start = UInt64(truncatingIfNeeded: step & 0xFF)
                let delta = UInt64(truncatingIfNeeded: step &>> 8)
                let reached = (values &+ (128 &- start) &* ones) & tops
                let mask = reached | (reached &- (reached &>> 7))
                symbols = sum(symbols, mask & (delta &* ones))
                index &+= 1
            }
            return symbols
        }
    }
#endif
