# binary

Use this package when bytes must have an exact, explicit layout: fixed-width integers written and read in a chosen byte order, bytes or integers rendered as Base 16, 32, 58, 62, 64 or 85 text, LEB128 variable-length integers, values serialized into a byte buffer, or a read and write position tracked over a byte span.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/binary", branch: "main")`
- `.product(name: "Binary", package: "binary")`
- `.product(name: "Binary CPU Integration", package: "binary")`
- `.product(name: "Binary Parser", package: "binary")`, which needs `traits: ["Parser"]` on the `.package` line
- `.product(name: "Binary Standard Library Integration", package: "binary")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Binary` (library)
- `Binary CPU Integration` (library)
- `Binary Parser` (library)
- `Binary Standard Library Integration` (library)

## Traits

- `Base`
- `Byte`
- `LEB128`
- `Serializer`
- `Cursor`
- `Parser`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Binary

- `Binary` (enum)
- `Binary.Base` (enum)
- `Binary.Base.16` (enum)
- `Binary.Base.16.Alphabet` (typealias)
- `Binary.Base.32` (enum)
- `Binary.Base.32.Alphabet` (typealias)
- `Binary.Base.58` (struct)
- `Binary.Base.58.Alphabet` (typealias)
- `Binary.Base.62` (struct)
- `Binary.Base.62.Alphabet` (typealias)
- `Binary.Base.64` (enum)
- `Binary.Base.64.Alphabet` (typealias)
- `Binary.Base.85` (struct)
- `Binary.Base.85.Alphabet` (typealias)
- `Binary.Base.Alphabet` (struct)
- `Binary.Base.Decode` (enum)
- `Binary.Base.Decode.Error` (enum)
- `Binary.Base.Digits` (struct)
- `Binary.Base.Encode` (enum)
- `Binary.Base.Encode.Error` (enum)
- `Binary.Base.Padding` (enum)
- `Binary.Base.Sensitivity` (enum)
- `Binary.Base.Trailing` (enum)
- `Binary.Cursor` (struct)
- `Binary.Cursor.Error` (typealias)
- `Binary.Cursor.Field` (typealias)
- `Binary.Endianness` (enum)
- `Binary.LEB128` (enum)
- `Binary.LEB128.Decode` (enum)
- `Binary.LEB128.Error` (enum)
- `Binary.LEB128.Signed` (struct)
- `Binary.LEB128.Signed.Body` (typealias)
- `Binary.LEB128.Signed.Failure` (typealias)
- `Binary.LEB128.Signed.Input` (typealias)
- `Binary.LEB128.Signed.Output` (typealias)
- `Binary.LEB128.Unsigned` (struct)
- `Binary.LEB128.Unsigned.Body` (typealias)
- `Binary.LEB128.Unsigned.Failure` (typealias)
- `Binary.LEB128.Unsigned.Input` (typealias)
- `Binary.LEB128.Unsigned.Output` (typealias)
- `Binary.Reader` (struct)
- `Binary.Reader.Error` (typealias)
- `Binary.Serializable` (protocol)
- `Binary.Serializer` (struct)
- `Binary.Serializer.Body` (typealias)
- `Binary.Serializer.Buffer` (typealias)
- `Binary.Serializer.Failure` (typealias)
- `Binary.Serializer.Output` (typealias)

### Binary_Parser

- `Binary.Machine` (enum)
- `Binary.Machine.Builder` (struct)
- `Binary.Machine.Expression` (struct)
- `Binary.Machine.Fault` (enum)
- `Binary.Machine.Instruction` (enum)
- `Binary.Machine.Parser` (struct)
- `Binary.Machine.Reference` (struct)
- `Binary.Parse` (enum)
- `Binary.Parse.Access` (struct)
- `Binary.Parse.Converting` (struct)
- `Binary.Parse.Converting.Error` (enum)
- `Binary.Parse.Converting.Failure` (typealias)
- `Binary.Parse.Converting.Input` (typealias)
- `Binary.Parse.Converting.Output` (typealias)
- `Binary.Parse.Error` (enum)
- `Binary.Parse.Failure` (enum)
- `Binary.Parse.Inline` (struct)
- `Binary.Parse.Inline.Failure` (typealias)
- `Binary.Parse.Inline.Input` (typealias)
- `Binary.Parse.Inline.Output` (typealias)
- `Binary.Parse.Validated` (struct)
- `Binary.Parse.Validated.Error` (enum)
- `Binary.Parse.Validated.Failure` (typealias)
- `Binary.Parse.Validated.Input` (typealias)
- `Binary.Parse.Validated.Output` (typealias)
- `Binary.Parse.Variable` (struct)
- `Binary.Parse.Variable.Failure` (typealias)
- `Binary.Parse.Variable.Input` (typealias)
- `Binary.Parse.Variable.Output` (typealias)
- `Binary.Parseable` (protocol)
- `Binary.Parser` (struct)
- `Binary.Parser.Body` (typealias)
- `Binary.Parser.Failure` (typealias)
- `Binary.Parser.Input` (typealias)
- `Binary.Parser.Output` (typealias)
