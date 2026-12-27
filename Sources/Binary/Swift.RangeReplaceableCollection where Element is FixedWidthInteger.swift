public import Byte

extension Swift::RangeReplaceableCollection where Element: FixedWidthInteger {

    @inlinable
    public init?<Bytes: Swift::Collection>(
        bytes: Bytes,
        endianness: Binary.Endianness = .little
    ) where Bytes.Element == Byte {
        let size = MemoryLayout<Element>.size
        guard bytes.count.isMultiple(of: size) else { return nil }

        self.init()
        reserveCapacity(bytes.count / MemoryLayout<Element>.stride)

        var start = bytes.startIndex
        while start != bytes.endIndex {
            var element: Element = 0
            for position in 0..<size {
                let index = endianness == .little ? position : size - 1 - position
                element |=
                    Element(truncatingIfNeeded: bytes[start].bitPattern)
                    &<< Element(truncatingIfNeeded: index &* 8)
                bytes.formIndex(after: &start)
            }
            append(element)
        }
    }
}
