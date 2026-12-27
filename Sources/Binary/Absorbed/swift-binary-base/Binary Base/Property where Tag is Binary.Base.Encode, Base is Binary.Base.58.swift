#if Base
    public import Property

    extension Property where Tag == Binary.Base.Encode, Base == Binary.Base.`58` {

        public func callAsFunction(_ value: UInt64, alphabet: Binary.Base.`58`.Alphabet) -> String {
            alphabet.text(of: value)
        }
    }
#endif
