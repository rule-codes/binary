#if Parser
    import Binary
    import Byte
    import Cardinal
    import Machine
    import Testing

    @testable import Binary_Parser

    @Suite struct `Binary.Machine.Builder Tests` {
        private func octets(_ values: UInt8...) -> [Byte] {
            values.map(Byte.init(bitPattern:))
        }

        private func fault<Output>(_ parser: Binary.Machine.Parser<Output>, _ bytes: [Byte]) -> Binary.Machine.Fault? {
            do throws(Binary.Machine.Fault) {
                var input = bytes[...]
                _ = try parser.parse(&input)
                return nil
            } catch {
                return error
            }
        }

        private func foreign() -> Binary.Machine.Expression<UInt8> {
            var escaped: Binary.Machine.Expression<UInt8>?
            _ = Binary.Machine.build { builder in
                let first = Binary.Machine.u8(in: &builder)
                escaped = first
                return first
            }
            return escaped!
        }

        @Test
        func `An expression of another builder is malformed as the root`() {
            let expression = foreign()
            #expect(fault(Binary.Machine.build { _ in expression }, octets(1)) == .malformed)
        }

        @Test
        func `An expression of another builder never stands for a node of another type`() {
            let expression = foreign()
            let parser: Binary.Machine.Parser<UInt8> = Binary.Machine.build { builder in
                _ = Binary.Machine.end(in: &builder)
                return expression
            }
            #expect(fault(parser, []) == .malformed)
        }

        @Test
        func `Every combinator refuses an expression of another builder`() {
            let expression = foreign()
            #expect(fault(Binary.Machine.build { expression.map({ $0 }, in: &$0) }, octets(1)) == .malformed)
            #expect(
                fault(
                    Binary.Machine.build { expression.map({ value throws(Binary.Machine.Fault) in value }, in: &$0) },
                    octets(1)
                ) == .malformed
            )
            #expect(fault(Binary.Machine.build { Binary.Machine.choice(expression, in: &$0) }, octets(1)) == .malformed)
            let pair: Binary.Machine.Parser<UInt8> = Binary.Machine.build { builder in
                let own = Binary.Machine.u8(in: &builder)
                return Binary.Machine.sequence(own, expression, combine: { $0 | $1 }, in: &builder)
            }
            #expect(fault(pair, octets(1, 2)) == .malformed)
        }

        @Test
        func `A choice goes on after an expression of another builder`() throws {
            let expression = foreign()
            let parser = Binary.Machine.build { builder in
                Binary.Machine.choice(expression, Binary.Machine.u8(in: &builder), in: &builder)
            }
            var input = octets(7)[...]
            #expect(try parser.parse(&input) == 7)
        }

        @Test
        func `A reference of another builder is malformed`() {
            var escaped: Binary.Machine.Reference<UInt8>?
            _ = Binary.Machine.recursive { (builder, reference: Binary.Machine.Reference<UInt8>) in
                escaped = reference
                return Binary.Machine.u8(in: &builder)
            }
            let reference = escaped!
            #expect(fault(Binary.Machine.build { reference.expression(in: &$0) }, octets(1)) == .malformed)
        }

        @Test
        func `A recursive parser whose builder was swapped for another is malformed where it recurs`() {
            let parser: Binary.Machine.Parser<UInt8> = Binary.Machine.recursive { outer, reference in
                _ = Binary.Machine.build { inner in
                    swap(&inner, &outer)
                    return Binary.Machine.u8(in: &inner)
                }
                return reference.expression(in: &outer)
            }
            #expect(fault(parser, octets(1)) == .malformed)
        }

        @Test
        func `The next step of a node can depend on the value before it`() throws {
            let parser: Binary.Machine.Parser<UInt16> = Binary.Machine.build { builder in
                let little = builder.node(of: Binary.Machine.u16le(in: &builder))
                let big = builder.node(of: Binary.Machine.u16be(in: &builder))
                let order = builder.node(of: Binary.Machine.u8(in: &builder))
                let next = builder.inner.captures.insert { (order: UInt8) in order == 0 ? little : big }
                return builder.expression(.flatMap(child: order, next: .init(capture: next)))
            }
            var little = octets(0, 1, 2)[...]
            #expect(try parser.parse(&little) == 0x0201)
            var big = octets(1, 1, 2)[...]
            #expect(try parser.parse(&big) == 0x0102)
        }
    }
#endif
