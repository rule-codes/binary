#if Base
    extension Binary.Base {

        public struct `85`: Sendable {

            public init() {}
        }
    }

    extension Binary.Base.`85` {

        public typealias Alphabet = Binary.Base.Digits<85>
    }
#endif

#if Base
    public import Property

    extension Binary.Base.`85` {

        public static var decode: Property<Binary.Base.Decode, Self> {
            Property<Binary.Base.Decode, Self>(.init())
        }
    }
#endif

#if Base
    public import Property

    extension Binary.Base.`85` {

        public static var encode: Property<Binary.Base.Encode, Self> {
            Property<Binary.Base.Encode, Self>(.init())
        }
    }

    extension Binary.Base.`85`: Swift.Equatable {}
    extension Binary.Base.`85`: Swift.Hashable {}
#endif
