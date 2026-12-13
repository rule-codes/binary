# binary

Use this package when bytes must have an exact, explicit layout: fixed-width integers written and read in a chosen byte order, bytes or integers rendered as Base 16, 32, 58, 62, 64 or 85 text, LEB128 variable-length integers, values serialized into a byte buffer, or a read and write position tracked over a byte span. Start from `Binary.Endianness` with the integer and byte-collection extensions; for the other tasks start from ``Binary.Base.`64` `` (and its siblings), `Binary.LEB128.Unsigned<T>` and `Binary.LEB128.Signed<T>`, `Binary.Serializable` or `Binary.Serializer<Value>`, and `Binary.Reader<Storage>` or `Binary.Cursor<Storage>`. The `Byte` type itself comes from byte; for parsing or serializing that is not about byte layout, use the `Parsing` and `Serializing` protocols from parser and serializer, which `Binary.LEB128.Unsigned<T>`, `Binary.LEB128.Signed<T>` and `Binary.Serializer<Value>` conform to.

Use this package to decode byte input into Swift values. For a structured format (sequences, alternatives, repetition, recursion, LEB128), describe the grammar with `Binary.Machine.build(_:)` or `Binary.Machine.recursive(depth:_:)`. This produces a `Binary.Machine.Parser<Output>`, which you run on a byte span with `parse(_:)`, `parse(prefix:)` or `parse(whole:)`, or wrap in `Binary.Parser<Value>` with `Binary.Parser.machine(_:)` to run it on an `ArraySlice<Byte>`. For a single fixed-layout value from an `ArraySlice<Byte>`, use `Binary.Parse.Variable<T>`, `Binary.Parse.Validated<T>`, `Binary.Parse.Converting<Source, Target>` or `Binary.Parse.Inline<Count, Element>`, and reach them through `.parse.prefix` or `.parse.whole` (`Binary.Parse.Access<P>`). To make a type decode itself from a byte collection, conform it to `Binary.Parseable`. To convert a complete byte array to an integer without a cursor, use `init?(bytes:endianness:)` directly. These parsers are behind the trait `Parser`.

## Laws

- An integer encodes to exactly `MemoryLayout<Self>.size` bytes holding its two's-complement bit pattern, so `Swift.Int` and `Swift.UInt` are 8 bytes on 64-bit targets and 4 on 32-bit ones.
- Decoding with the same `Binary.Endianness` is the inverse of encoding, in both directions: bytes to integer to bytes gives back the same bytes.
- Decoding one integer yields `nil` unless the byte count equals its size. Decoding a collection of integers yields `nil` unless the byte count is a multiple of the element size; empty input decodes to an empty collection.
- A `Swift.Double` or `Swift.Float` encodes to its `bitPattern` in 8 or 4 bytes, in the order asked for, and decodes back to the same bit pattern: `-0.0` and every NaN payload are written as they are held, and decoding yields `nil` unless the byte count is 8 or 4.
- A `Swift.Bool` is one byte, 1 for true and 0 for false. Decoding yields `nil` for any other byte and for any count but one.
- A `Cardinal` encodes to its value as a `Swift.UInt64`, 8 bytes. Decoding yields `nil` unless there are 8 bytes and the value fits a `Swift.UInt`.
- A `Tagged` whose underlying value is a `Swift.Double` encodes to that `Double`'s bytes and decodes from them.
- `Binary.Endianness.native` is fixed when the code is compiled, `Binary.Endianness.network` is `.big`, and `opposite` (also prefix `!`) undoes itself.
- Base 16, 32 and 64 encode a byte array. Base 58, 62 and 85 encode one `Swift.UInt64` as a positional number, most significant digit first. Zero becomes the alphabet's first byte. A custom alphabet with the wrong number of bytes traps.
- Decoding fails (`nil`) on any byte outside the alphabet, on Base 16 input of odd length, and on a Base 58, 62 or 85 value above `Swift.UInt64.max`.
- With a `pad` byte, Base 32 encoding pads the output to a multiple of 8 characters and Base 64 to a multiple of 4. Decoding strips every trailing pad byte, then decodes leniently: it does not check how many pad bytes there were, and it drops leftover bits instead of rejecting them.
- `[Byte](leb128:)` always produces the shortest encoding. Signed values stop as soon as the sign bit of the last group extends to the rest of the value.
- Decoding accepts encodings longer than the shortest form, as long as they do not use more 7-bit groups than the target width needs. It throws `.overflow(bitWidth:)` for a longer encoding even if the extra groups are zero, and for a final group whose bits beyond the width are not zero (unsigned) or do not repeat the sign (signed).
- On success, `parse(_:)` removes exactly the bytes of one value from the front of the slice and leaves the rest, with the slice's indices preserved. On `.overflow` it has already removed the rejected byte and every byte before it. On `.unterminated` it has removed all of the input.
- One `Binary.LEB128.Decode.unsigned` or `Binary.LEB128.Decode.signed` step that throws leaves `result` and `shift` untouched. A `shift` that is negative or at least the type's bit width is rejected as `.overflow`.
- Every conversion on a `Binary.Serializable` value (`bytes`, `serialize(into:)`, `append(_:)`, the array initialisers, `String`) goes through its single static `serialize(_:into:)`. Serializing appends to the buffer and never clears it.
- `withSpan` lends the bytes only for the duration of the closure.
- `String(_:)` decodes the bytes as UTF-8 and replaces invalid sequences instead of failing.
- The default `Binary.Serializable` conformance for an integer-backed raw-representable type writes in `Binary.Endianness.native` order, so its bytes differ between targets. `Binary.Serializer<Value>.rawValue(endianness:)` and the integer `serializer(endianness:)` witnesses always use the order you pass in. For `Swift.Int8` and `Swift.UInt8` that order has no effect.
- `Binary.Reader<Storage>` keeps `0 <= index <= count`. `Binary.Cursor<Storage>` keeps `0 <= cursor[.reader] <= cursor[.writer] <= count`. `count` is the storage's span length, read once at initialisation. Neither type reads or writes the bytes; each only tracks positions over them. A new cursor starts with both indices at zero, so nothing is readable until `move(.writer, by:)` or `move(.writer, to:)` moves the writer forward.
- Every throwing operation either succeeds completely or throws and leaves both indices as they were. For `Binary.Cursor<Storage>`, the reader passing the writer (or the writer falling behind the reader) is `.invariant`. The writer passing `count`, or the reader going below zero, is `.bounds`. An offset or position that does not fit in `Swift.Int`, or arithmetic that overflows, is `.overflow`. For `Binary.Reader<Storage>`, any position outside `0...count` is `.bounds`.
- The `Binary.Cursor<Storage>` initialiser that takes explicit indices checks that the reader does not pass the writer before it checks the writer against `count`.
- The `__unchecked:` variants check the same conditions with `precondition` and trap instead of throwing. Their moves add the offset with wrapping arithmetic, so an offset or a sum outside the `Swift.Int` range wraps around before the precondition runs.
- `reset()` sets every index back to zero, which leaves a `Binary.Cursor<Storage>` with nothing readable.

### Binary CPU Integration

- `CPU.Timestamp` and `CPU.Integrity.Cyclic.Checksum` serialize their raw value in host byte order and append to the buffer rather than replacing it. The bytes are therefore not portable between machines of different endianness.

### Binary Parser

- `Binary.Machine.choice` is ordered choice. Each alternative starts from the position where the choice began. The first alternative that succeeds commits: a later failure never backtracks into the remaining alternatives. When every alternative fails, the last alternative's fault is thrown.
- `Binary.Machine.many` and `Binary.Machine.fold` are greedy and never fail. They stop at the first element that fails, rewind to the end of the last complete element, and return the elements (or accumulator) gathered so far, which may be empty (or `initial`).
- `Binary.Machine.optional` never fails. If its child fails, even partway through, the input rewinds to where the child started and the result is `nil`.
- Every fault can be recovered by an enclosing `Binary.Machine.choice`, `Binary.Machine.many`, `Binary.Machine.fold` or `Binary.Machine.optional`, the same way input shortfalls are: this includes faults thrown from a throwing `map` and depth faults.
- `Binary.Machine.many` and `Binary.Machine.fold` also stop at an element that succeeds without consuming input. That element is dropped (not appended, not combined), so `many` over a child that never consumes returns an empty array.
- If a fault reaches the caller, the input is not rewound. It stays where the failing step left it.
- `Binary.Machine.recursive(depth:_:)` counts nested entries through its reference. Entering past `depth` faults with `.depthExceeded(limit:)`. A `nil` limit means recursion is unbounded. The interpreter keeps its own frame stack, so deep nesting does not grow the Swift call stack.
- Unsigned LEB128 and signed LEB128 fault with `.insufficientBytes(need: 1, have: 0)` when the input ends before a terminating byte. They fault with `.leb128Overflow` when the encoding exceeds 64 bits.
- On byte spans, `parse(_:)` and `parse(prefix:)` accept trailing bytes. `parse(whole:)` faults with `.expectedEnd(remaining:)`, which carries the exact number of unconsumed bytes, and `Binary.Parser.parse(_:)` on a `[Byte]` does the same. Span entry points copy the bytes first, so results never borrow from the span, and the consumed count is measured from the span's own start.
- `Binary.Parse.Access.whole(_:)` reports a parser failure as `.left` and leftover input as `.right(.end(remaining:))`.
- `Binary.Parseable` conformances for `RawRepresentable` and `UInt32`, and `RawRepresentable.parser`, always decode little-endian.
- `Binary.Parseable` conformances for `Swift.Array`, `ArraySlice` and `ContiguousArray` of `Byte` consume all remaining input.
- In `Binary.Parseable`, `Binary.Parse.Validated<T>`, `Binary.Parse.Converting<Source, Target>` and `RawRepresentable.parser`, a short input consumes nothing. A value that decodes but is rejected (an invalid raw value or a target overflow) has already consumed its bytes.
- `Binary.Parse.Variable<T>` reads between 1 and `MemoryLayout<T>.size` bytes, and its initializer traps for any other count. When `T` is signed, it sign-extends from the most significant byte read.
