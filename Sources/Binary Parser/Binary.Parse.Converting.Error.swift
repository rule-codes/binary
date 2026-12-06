#if Parser
    public import Binary

    extension Binary.Parse.Converting {

        public enum Error: Swift::Error {

            case endOfInput(expected: String)

            case overflow(source: Source)
        }
    }

    extension Binary.Parse.Converting.Error: Sendable where Source: Sendable {}

    extension Binary.Parse.Converting.Error: CustomStringConvertible {

        public var description: String {
            switch self {
            case .endOfInput(let expected):
                return "End of input: expected \(expected)"

            case .overflow(let source):
                return "Value \(source) cannot be represented as \(Target.self)"
            }
        }
    }
#endif
