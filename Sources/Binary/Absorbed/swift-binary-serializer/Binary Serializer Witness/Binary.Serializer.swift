#if Serializer
    public import Byte
    public import Witness

    extension Binary {

        public struct Serializer<Value>: Witness.`Protocol` {
            @usableFromInline
            let _serialize: (Value, inout [Byte]) -> Void

            @inlinable
            public init(
                serialize: @escaping (Value, inout [Byte]) -> Void
            ) {
                self._serialize = serialize
            }
        }
    }

    extension Binary.Serializer {

        /// The bytes of `value`.
        @inlinable
        public func serialize(_ value: Value) -> [Byte] {
            var out: [Byte] = []
            _serialize(value, &out)
            return out
        }
    }
#endif
