#if Serializer
    public import Binary
    internal import Byte

    extension Array where Element == UInt8 {

        @_disfavoredOverload
        public init<S: Binary.Serializable>(_ serializable: S) {
            var typed: [Byte] = []
            S.serialize(serializable, into: &typed)
            self = typed.map({ $0.bitPattern })
        }
    }
#endif
