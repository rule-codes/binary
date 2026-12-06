#if Serializer
    public import Binary
    internal import Byte

    extension ContiguousArray where Element == UInt8 {

        @_disfavoredOverload
        public init<S: Binary.Serializable>(_ serializable: S) {
            var typed: ContiguousArray<Byte> = []
            S.serialize(serializable, into: &typed)
            self = ContiguousArray(typed.map({ $0.bitPattern }))
        }
    }
#endif
