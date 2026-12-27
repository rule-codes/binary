#if LEB128
    extension Binary.LEB128 {

        public enum Decode {}
    }

    extension Binary.LEB128.Decode {

        @inlinable
        package static func unsigned<T: FixedWidthInteger>(
            byte: UInt8,
            into result: inout T,
            shift: inout Int
        ) throws(Binary.LEB128.Error) -> Bool {
            if shift < 0 || shift >= T.bitWidth {

                throw .overflow(bitWidth: T.bitWidth)
            }
            let done = (byte & 0x80) == 0
            guard done || T.bitWidth &- shift > 7 else { throw .overflow(bitWidth: T.bitWidth) }
            guard let payload = T(exactly: byte & 0x7F), payload <= T.max >> shift else {
                throw .overflow(bitWidth: T.bitWidth)
            }
            result |= payload << shift
            shift += 7
            return done
        }

        @inlinable
        package static func signed<T: FixedWidthInteger>(
            byte: UInt8,
            into result: inout T,
            shift: inout Int
        ) throws(Binary.LEB128.Error) -> Bool {
            if shift < 0 || shift >= T.bitWidth {

                throw .overflow(bitWidth: T.bitWidth)
            }
            let done = (byte & 0x80) == 0
            guard done || T.bitWidth &- shift > 7 else { throw .overflow(bitWidth: T.bitWidth) }
            if done, shift + 7 > T.bitWidth {

                let fitBits = T.bitWidth - shift
                let region = (byte & 0x7F) >> (fitBits - 1)
                let allOnes = UInt8.max &>> UInt8(truncatingIfNeeded: fitBits)
                if region != 0, region != allOnes {
                    throw .overflow(bitWidth: T.bitWidth)
                }
            }
            let payload = T(truncatingIfNeeded: byte & 0x7F)
            result |= payload &<< T(truncatingIfNeeded: shift)
            shift += 7
            if done, shift < T.bitWidth, (byte & 0x40) != 0 {

                result |= ~T.zero &<< T(truncatingIfNeeded: shift)
            }
            return done
        }
    }
#endif
