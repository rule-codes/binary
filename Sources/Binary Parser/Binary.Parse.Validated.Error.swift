#if Parser
    public import Binary

    extension Binary.Parse.Validated {

        public enum Error: Swift::Error {

            case endOfInput(expected: String)

            case invalid(rawValue: T.RawValue)
        }
    }

    extension Binary.Parse.Validated.Error: Sendable where T.RawValue: Sendable {}

    extension Binary.Parse.Validated.Error: CustomStringConvertible {

        public var description: String {
            switch self {
            case .endOfInput(let expected):
                return "End of input: expected \(expected)"

            case .invalid(let rawValue):
                return "Invalid raw value \(rawValue) for \(T.self)"
            }
        }
    }

    extension Binary.Parse.Validated.Error: Equatable where T.RawValue: Equatable {}

    extension Binary.Parse.Validated.Error: Hashable where T.RawValue: Hashable {}
#endif
