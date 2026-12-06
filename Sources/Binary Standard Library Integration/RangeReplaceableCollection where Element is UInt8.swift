#if Serializer
    public import Binary
    internal import Byte

    extension RangeReplaceableCollection where Element == UInt8 {

        @_disfavoredOverload
        public mutating func append<S: Binary.Serializable>(_ serializable: S) {
            var byteBuffer: ContiguousArray<Byte> = []
            S.serialize(serializable, into: &byteBuffer)
            self.append(contentsOf: byteBuffer.lazy.map({ $0.bitPattern }))
        }
    }
#endif
