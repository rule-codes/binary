#if Parser
    import Binary
    import Byte
    import Span
    import Testing

    @testable import Binary_Parser

    private func octets(_ values: UInt8...) -> [Byte] {
        values.map(Byte.init(bitPattern:))
    }

    private func alternatives() -> Binary.Machine.Parser<[Byte]> {
        Binary.Machine.build { builder in
            Binary.Machine.choice(
                Binary.Machine.bytes(octets(0x01, 0x02), in: &builder),
                Binary.Machine.bytes(octets(0x01), in: &builder),
                in: &builder
            )
        }
    }

    private struct Outcome: Equatable {
        let result: Result<[Byte], Binary.Machine.Fault>
        let consumed: Int
    }

    private func borrowed(_ encoded: [Byte]) -> Outcome {
        do throws(Binary.Machine.Fault) {
            let prefix = try encoded.span.parse(prefix: alternatives())
            return Outcome(result: .success(prefix.value), consumed: Int(bitPattern: prefix.count))
        } catch {
            return Outcome(result: .failure(error), consumed: 0)
        }
    }

    private func sliced(_ encoded: [Byte]) -> Outcome {
        var input = encoded[...]
        do throws(Binary.Machine.Fault) {
            let value = try alternatives().parse(&input)
            return Outcome(result: .success(value), consumed: encoded.count - input.count)
        } catch {
            return Outcome(result: .failure(error), consumed: 0)
        }
    }

    extension Binary.Machine {
        @Suite
        struct Differential {

            @Test(arguments: [
                octets(0x01, 0x02),
                octets(0x01, 0x02, 0x03),
                octets(0x01, 0x03),
                octets(0x01),
                octets(0x02),
                octets(),
            ])
            func `span entry points agree with the slice runner`(_ encoded: [Byte]) {
                #expect(borrowed(encoded) == sliced(encoded))
            }

            @Test
            func `a failed alternative rolls back before the next one`() {
                #expect(borrowed(octets(0x01, 0x03)) == Outcome(result: .success(octets(0x01)), consumed: 1))
            }

            @Test
            func `the output outlives the source span`() throws {
                func parsed() throws(Binary.Machine.Fault) -> [Byte] {
                    let encoded = octets(0x01, 0x02, 0x09)
                    return try encoded.span.parse(alternatives())
                }
                #expect(try parsed() == octets(0x01, 0x02))
            }
        }
    }
#endif
