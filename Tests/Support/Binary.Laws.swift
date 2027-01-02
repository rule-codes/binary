public import Binary

#if Parser
    public import Binary_Parser
#endif

extension Binary {

    public enum Laws {}
}

#if Serializer
    extension Binary.Laws {

        @inlinable
        public static func appending<T: Binary.Serializable>(_ value: T, to prefix: [Byte]) -> Bool {
            var buffer = prefix
            T.serialize(value, into: &buffer)
            return buffer == prefix + value.bytes
        }

        @inlinable
        public static func spanning<T: Binary.Serializable>(_ value: T) -> Bool {
            let bytes = value.bytes
            return T.withSpan(value) { span in
                span.count == bytes.count && bytes.indices.allSatisfy { span[$0] == bytes[$0] }
            }
        }
    }
#endif

#if Parser
    extension Binary.Laws {

        @inlinable
        public static func consumption<T: Binary.Parseable, Source: RangeReplaceableCollection>(
            _ type: T.Type,
            from source: Source
        ) -> Bool where Source.Element == Byte {
            var remaining = source
            do throws(Binary.Parse.Failure) {
                _ = try T.parse(from: &remaining)
            } catch {
                return true
            }
            return remaining.count <= source.count && source.suffix(remaining.count).elementsEqual(remaining)
        }
    }
#endif
