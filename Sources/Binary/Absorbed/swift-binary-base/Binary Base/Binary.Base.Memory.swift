#if Base
    import Byte

    extension Binary.Base {

        @usableFromInline
        enum Memory {}
    }

    extension Binary.Base.Memory {

        @inlinable
        @inline(__always)
        static func scratch<Element>(_ body: (UnsafeMutablePointer<Element>) -> Void) {
            withUnsafeTemporaryAllocation(of: Element.self, capacity: 480) { buffer in
                if let start = buffer.baseAddress { unsafe body(start) }
            }
        }

        @inlinable
        static func octets<Element>(at start: UnsafePointer<Element>) -> UnsafePointer<UInt8> {
            unsafe UnsafeRawPointer(start).assumingMemoryBound(to: UInt8.self)
        }

        @inlinable
        static func pieces<Elements: Swift::Collection>(
            of elements: Elements,
            _ body: (UnsafePointer<UInt8>, Int) -> Void
        ) {
            let whole: Void? = elements.withContiguousStorageIfAvailable { buffer in
                if let start = buffer.baseAddress { unsafe body(octets(at: start), buffer.count) }
            }
            guard whole == nil else { return }
            unsafe scratch { (start: UnsafeMutablePointer<Elements.Element>) in
                var count = 0
                for element in elements {
                    if count == 240 {
                        unsafe body(octets(at: start), count)
                        count = 0
                    }
                    unsafe (start + count).initialize(to: element)
                    count &+= 1
                }
                unsafe body(octets(at: start), count)
            }
        }

        @inlinable
        static func span(at start: UnsafePointer<UInt8>, _ count: Int, _ body: (Swift::Span<Byte>) -> Void) {
            unsafe start.withMemoryRebound(to: Byte.self, capacity: count) { start in
                unsafe body(UnsafeBufferPointer(start: start, count: max(count, 0)).span)
            }
        }

        @inlinable
        @_lifetime(output: copy output)
        static func append<Failure: Swift.Error>(
            to output: inout Swift::OutputSpan<Byte>,
            _ body: (UnsafeMutablePointer<UInt8>?, Int) throws(Failure) -> Int
        ) throws(Failure) {
            try unsafe output.withUnsafeMutableBufferPointer { buffer, count throws(Failure) in
                let free = unsafe buffer.baseAddress.map { unsafe UnsafeMutableRawPointer($0 + count).assumingMemoryBound(to: UInt8.self) }
                count &+= try unsafe body(free, buffer.count &- count)
            }
        }
    }

    extension Binary.Base.Memory {

        @inline(__always)
        static func load<Word: FixedWidthInteger & BitwiseCopyable>(_ source: UnsafePointer<UInt8>, as _: Word.Type) -> Word {
            unsafe Word(bigEndian: UnsafeRawPointer(source).loadUnaligned(as: Word.self))
        }

        @inline(__always)
        static func store(_ word: some FixedWidthInteger & BitwiseCopyable, at target: UnsafeMutablePointer<UInt8>) {
            unsafe UnsafeMutableRawPointer(target).storeBytes(of: word.bigEndian, as: type(of: word))
        }
    }
#endif
