#if Base
    extension Binary.Base {

        public struct `58`: Sendable {

            public init() {}
        }
    }

    extension Binary.Base.`58` {

        public typealias Alphabet = Binary.Base.Digits<58>
    }
#endif

#if Base
    public import Property

    extension Binary.Base.`58` {

        public static var decode: Property<Binary.Base.Decode, Self> {
            Property<Binary.Base.Decode, Self>(.init())
        }
    }
#endif

#if Base
    public import Property

    extension Binary.Base.`58` {

        public static var encode: Property<Binary.Base.Encode, Self> {
            Property<Binary.Base.Encode, Self>(.init())
        }
    }

    extension Binary.Base.`58`: Swift.Equatable {}
    extension Binary.Base.`58`: Swift.Hashable {}
#endif
