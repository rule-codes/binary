#if Serializer

    extension String {

        @_disfavoredOverload
        public init(_ bytes: [UInt8]) {
            self = String(decoding: bytes, as: UTF8.self)
        }

        @_disfavoredOverload
        public init(_ bytes: ArraySlice<UInt8>) {
            self = String(decoding: bytes, as: UTF8.self)
        }
    }
#endif
