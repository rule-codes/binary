#if Parser
    public import Binary
    public import Byte
    public import Index

    extension Binary.Parse {

        public struct Variable<T: FixedWidthInteger> {

            public let count: Index<Byte>.Count

            public let endianness: Binary.Endianness

            @inlinable
            public init(count: Index<Byte>.Count, endianness: Binary.Endianness) {
                precondition(
                    Int(bitPattern: count) > 0 && Int(bitPattern: count) <= MemoryLayout<T>.size,
                    "count must be between 1 and \(MemoryLayout<T>.size)"
                )
                self.count = count
                self.endianness = endianness
            }
        }
    }

    extension Binary.Parse.Variable: Parsing {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = T

        public typealias Failure = Parser::Parser.First.Error

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> T {
            let count = Int(bitPattern: self.count)
            guard input.count >= count else {
                throw .unexpected(expected: "\(count) bytes for variable-width integer")
            }

            let base = input.startIndex
            var result: T = 0

            switch endianness {
            case .little:

                for i in (0..<count) {
                    let term = T(truncatingIfNeeded: input[base + i].bitPattern) << (i * 8)
                    result |= term
                }

                if T.isSigned {

                    let signBit = (input[base + count - 1].bitPattern & 0x80) != 0
                    if signBit {

                        let shift = count * 8
                        if shift < T.bitWidth {
                            result |= ~T(0) << shift
                        }
                    }
                }

            case .big:

                for i in (0..<count) {

                    let term = T(truncatingIfNeeded: input[base + i].bitPattern) << ((count - 1 - i) * 8)
                    result |= term
                }

                if T.isSigned {
                    let signBit = (input[base].bitPattern & 0x80) != 0
                    if signBit {

                        let shift = count * 8
                        if shift < T.bitWidth {
                            result |= ~T(0) << shift
                        }
                    }
                }
            }

            input.removeFirst(count)
            return result
        }
    }

    extension Binary.Parse.Variable: Swift.Sendable where T: Swift.Sendable {}
    extension Binary.Parse.Variable: Swift.Equatable where T: Swift.Equatable {}
    extension Binary.Parse.Variable: Swift.Hashable where T: Swift.Hashable {}
#endif
