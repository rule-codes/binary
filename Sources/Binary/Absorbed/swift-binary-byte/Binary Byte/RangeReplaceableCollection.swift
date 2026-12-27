public import Byte

#if Byte

    extension RangeReplaceableCollection<Byte> {

        @inlinable

        public static func append<Buffer: RangeReplaceableCollection>(
            _ value: Byte,
            to buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(contentsOf: CollectionOfOne(value))
        }
    }
#endif

extension RangeReplaceableCollection<Byte> {

    @inlinable
    public init(_ value: some FixedWidthInteger, endianness: Binary.Endianness) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    @_disfavoredOverload
    public init(_ value: UInt8, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: Int8, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: UInt16, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: Int16, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: UInt32, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: Int32, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: UInt64, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @inlinable
    public init(_ value: Int64, endianness: Binary.Endianness = .little) {
        self.init(integer: value, endianness: endianness)
    }

    @usableFromInline
    internal init<Value: FixedWidthInteger>(integer value: Value, endianness: Binary.Endianness) {
        self.init()
        reserveCapacity(MemoryLayout<Value>.size)
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public init<Values: Swift::Collection>(
        serializing values: Values,
        endianness: Binary.Endianness = .little
    ) where Values.Element: FixedWidthInteger {
        self.init()
        let (capacity, overflow) = values.count.multipliedReportingOverflow(by: MemoryLayout<Values.Element>.size)
        if !overflow { reserveCapacity(capacity) }
        for value in values {
            value.bytes(into: &self, endianness: endianness)
        }
    }

    @inlinable
    public mutating func append(_ value: some FixedWidthInteger, endianness: Binary.Endianness) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    @_disfavoredOverload
    public mutating func append(_ value: UInt8, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: Int8, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: UInt16, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: Int16, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: UInt32, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: Int32, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: UInt64, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }

    @inlinable
    public mutating func append(_ value: Int64, endianness: Binary.Endianness = .little) {
        value.bytes(into: &self, endianness: endianness)
    }
}
