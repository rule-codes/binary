#if Base
    extension Binary.Base {

        public struct `32`: Sendable {

            public init() {}
        }
    }

    extension Binary.Base.`32` {

        /// The number of characters that encode `count` bytes: with `padded`, rounded up to a whole group of 8.
        public static func count(encoding count: Int, padded: Bool) -> Int {
            padded ? ((count + 4) / 5) * 8 : (count * 8 + 4) / 5
        }

        /// The most bytes that `count` characters, without padding, decode to.
        public static func count(decoding count: Int) -> Int {
            (count * 5) / 8
        }
    }
#endif


#if Base
    public import Property

    extension Binary.Base.`32` {

        public static var decode: Property<Binary.Base.Decode, Self> {
            Property<Binary.Base.Decode, Self>(.init())
        }
    }
#endif

#if Base
    public import Property

    extension Binary.Base.`32` {

        public static var encode: Property<Binary.Base.Encode, Self> {
            Property<Binary.Base.Encode, Self>(.init())
        }
    }
#endif
