#if Serializer
    import Byte

    extension Int16 {

        @inlinable
        public static func serializer(endianness: Binary.Endianness) -> Binary.Serializer<Int16> {
            switch endianness {
            case .little:
                Binary.Serializer { value, output in
                    output.append(contentsOf: [Byte](value, endianness: .little))
                }

            case .big:
                Binary.Serializer { value, output in
                    output.append(contentsOf: [Byte](value, endianness: .big))
                }
            }
        }
    }
#endif
