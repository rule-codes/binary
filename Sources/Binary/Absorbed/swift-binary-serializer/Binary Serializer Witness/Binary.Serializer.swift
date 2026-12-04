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

        @available(*, deprecated, renamed: "serialize(_:)")
        @inlinable
        public func serializeToArray(_ value: Value) -> [Byte] {
            serialize(value)
        }

        @available(*, deprecated, renamed: "serialize(_:into:)")
        @inlinable
        public func serializeAppending(_ value: Value, to buffer: inout [Byte]) {
            serialize(value, into: &buffer)
        }
    }
#endif
