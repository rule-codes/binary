#if Parser
    public import Binary
    public import Byte
    public import Index
    import Machine
    public import Ordinal
    public import Parser

    extension Binary.Machine {

        public enum Fault: Swift::Error, Sendable, Equatable {

            case insufficientBytes(need: Index<Byte>.Count, have: Index<Byte>.Count)

            case unexpectedByte(expected: Byte, found: Byte?)

            case unexpectedBytes(expected: [Byte], found: [Byte])

            case expectedEnd(remaining: Index<Byte>.Count)

            case predicateFailed(byte: Byte)

            case depthExceeded(limit: Int)

            case leb128Overflow

            case noAlternativesMatched

            case malformed

            case outOfRange
        }
    }

    extension Parser::Parser.First.Error {

        /// The end-of-input error that `fault` gives when a value of the type `typeName` is parsed.
        @inlinable
        public init(_ fault: Binary.Machine.Fault, for typeName: String) {
            switch fault {
            case .insufficientBytes(let need, let have):
                self = .unexpected(
                    expected:
                        "\(Int(bitPattern: need)) bytes for \(typeName), have \(Int(bitPattern: have))"
                )

            case .unexpectedByte(let expected, let found):
                let foundStr = found.map { "0x\(String($0.bitPattern, radix: 16))" } ?? "EOF"
                self = .unexpected(
                    expected:
                        "byte 0x\(String(expected.bitPattern, radix: 16)) for \(typeName), found \(foundStr)"
                )

            case .unexpectedBytes(let expected, _):
                self = .unexpected(expected: "\(expected.count) byte sequence for \(typeName)")

            case .expectedEnd(let remaining):
                self = .unexpected(
                    expected: "end of input for \(typeName), \(Int(bitPattern: remaining)) bytes remain"
                )

            case .predicateFailed(let byte):
                self = .unexpected(
                    expected:
                        "byte satisfying predicate for \(typeName), got 0x\(String(byte.bitPattern, radix: 16))"
                )

            case .depthExceeded(let limit):
                self = .unexpected(expected: "recursion within depth \(limit) for \(typeName)")

            case .leb128Overflow:
                self = .unexpected(expected: "LEB128 value within bit width for \(typeName)")

            case .noAlternativesMatched:
                self = .unexpected(expected: "one of alternatives to match for \(typeName)")

            case .malformed:
                self = .unexpected(expected: "well-formed bytes for \(typeName)")

            case .outOfRange:
                self = .unexpected(expected: "in-range raw value for \(typeName)")
            }
        }
    }
#endif
