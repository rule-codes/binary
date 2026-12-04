#if Parser
    public import Binary
    import Byte

    extension Binary {

        public protocol Parseable: Sendable {

            static func parse<Source: RangeReplaceableCollection>(
                from source: inout Source
            ) throws(Binary.Parse.Failure) -> Self
            where Source.Element == Byte
        }
    }
#endif
