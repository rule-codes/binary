#if Parser
    public import Binary
    public import Byte
    import Cardinal
    import Cursor
    public import Index
    public import Machine
    import Ordinal
    import Tagged

    extension Binary.Machine {

        @safe
        public enum Instruction {

            case take1

            case take(Index<Byte>.Count)

            case skip(Index<Byte>.Count)

            case byte(Byte)

            case bytes([Byte])

            case end

            case u8
            case u16le
            case u16be
            case u32le
            case u32be
            case u64le
            case u64be

            case i8
            case i16le
            case i16be
            case i32le
            case i32be
            case i64le
            case i64be

            case uleb128
            case sleb128

            indirect case embedded(
                Machine::Machine.Program<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>,
                root: Machine::Machine.Node<Binary.Machine.Instruction, Binary.Machine.Fault, Machine::Machine.Capture.Mode.Unchecked>.ID
            )
        }
    }

    extension Binary.Machine.Instruction {

        func value<Input: Cursor.`Protocol` & Swift::Collection>(
            from input: inout Input
        ) throws(Binary.Machine.Fault) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>
        where Input.Element == Byte, Input.Failure == Never {
            switch self {
            case .take1:
                guard let byte = input.next() else { throw .insufficientBytes(need: .one, have: .zero) }
                return .make(byte)

            case .take(let count):
                let bytes = Swift::Array(try input.next(count))
                input.skip(bytes.count)
                return .make(bytes)

            case .skip(let count):
                input.skip(try input.next(count).count)
                return .make(())

            case .byte(let expected):
                guard let byte = input.first else { throw .insufficientBytes(need: .one, have: .zero) }
                guard byte == expected else { throw .unexpectedByte(expected: expected, found: byte) }
                input.skip(1)
                return .make(byte)

            case .bytes(let expected):
                let found = try input.next(Index<Byte>.Count(Cardinal(UInt(expected.count))))
                guard found.elementsEqual(expected) else {
                    throw .unexpectedBytes(expected: expected, found: Swift::Array(found))
                }
                input.skip(expected.count)
                return .make(expected)

            case .end:
                guard input.isEmpty else {
                    throw .expectedEnd(remaining: Index<Byte>.Count(Cardinal(UInt(input.count))))
                }
                return .make(())

            case .u8: return .make(try input.integer(UInt8.self, .little))
            case .u16le: return .make(try input.integer(UInt16.self, .little))
            case .u16be: return .make(try input.integer(UInt16.self, .big))
            case .u32le: return .make(try input.integer(UInt32.self, .little))
            case .u32be: return .make(try input.integer(UInt32.self, .big))
            case .u64le: return .make(try input.integer(UInt64.self, .little))
            case .u64be: return .make(try input.integer(UInt64.self, .big))
            case .i8: return .make(try input.integer(Int8.self, .little))
            case .i16le: return .make(try input.integer(Int16.self, .little))
            case .i16be: return .make(try input.integer(Int16.self, .big))
            case .i32le: return .make(try input.integer(Int32.self, .little))
            case .i32be: return .make(try input.integer(Int32.self, .big))
            case .i64le: return .make(try input.integer(Int64.self, .little))
            case .i64be: return .make(try input.integer(Int64.self, .big))

            case .uleb128:
                return .make(try input.leb128(UInt64.self, Binary.LEB128.Decode.unsigned))

            case .sleb128:
                return .make(try input.leb128(Int64.self, Binary.LEB128.Decode.signed))

            case .embedded(let program, let root):
                var run = Binary.Machine.Run<Input>(program: program)
                return try run.value(of: root, from: &input)
            }
        }
    }

    extension Cursor.`Protocol` where Self: Swift::Collection, Element == Byte, Failure == Never {

        fileprivate func next(_ need: Index::Index<Byte>.Count) throws(Binary.Machine.Fault) -> SubSequence {
            let bytes = prefix(need)
            let have = Index::Index<Byte>.Count(Cardinal(UInt(bytes.count)))
            guard have == need else { throw .insufficientBytes(need: need, have: have) }
            return bytes
        }

        fileprivate mutating func skip(_ count: Int) {
            var left = count
            while left > 0 {
                _ = next()
                left -= 1
            }
        }

        fileprivate mutating func integer<Integer: FixedWidthInteger>(
            _: Integer.Type,
            _ endianness: Binary.Endianness
        ) throws(Binary.Machine.Fault) -> Integer {
            let size = MemoryLayout<Integer>.size
            let start = checkpoint
            var value: Integer = 0
            var read = 0
            while read < size, let byte = next() {
                value = value << 8 | Integer(truncatingIfNeeded: byte.bitPattern)
                read += 1
            }
            guard read == size else {
                seek(to: start)
                throw .insufficientBytes(
                    need: Index::Index<Byte>.Count(Cardinal(UInt(size))),
                    have: Index::Index<Byte>.Count(Cardinal(UInt(count)))
                )
            }
            return endianness == .little ? value.byteSwapped : value
        }

        fileprivate mutating func leb128<Integer: FixedWidthInteger>(
            _: Integer.Type,
            _ decode: (UInt8, inout Integer, inout Int) throws(Binary.LEB128.Error) -> Bool
        ) throws(Binary.Machine.Fault) -> Integer {
            var result: Integer = 0
            var shift = 0
            var done = false
            while !done {
                guard let byte = next() else { throw .insufficientBytes(need: .one, have: .zero) }
                do throws(Binary.LEB128.Error) {
                    done = try decode(byte.bitPattern, &result, &shift)
                } catch {
                    throw .leb128Overflow
                }
            }
            return result
        }
    }
#endif
