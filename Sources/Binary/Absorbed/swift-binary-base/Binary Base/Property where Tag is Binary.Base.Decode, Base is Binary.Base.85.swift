#if Base
    public import Property

    extension Property where Tag == Binary.Base.Decode, Base == Binary.Base.`85` {

        public func callAsFunction(_ text: borrowing String, alphabet: Binary.Base.`85`.Alphabet) -> UInt64? {
            alphabet.number(of: text)
        }
    }
#endif
