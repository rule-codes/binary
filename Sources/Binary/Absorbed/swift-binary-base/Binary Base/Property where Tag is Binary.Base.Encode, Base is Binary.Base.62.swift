#if Base
    public import Property

    extension Property where Tag == Binary.Base.Encode, Base == Binary.Base.`62` {

        public func callAsFunction(_ value: UInt64, alphabet: Binary.Base.`62`.Alphabet) -> String {
            alphabet.text(of: value)
        }

        public func callAsFunction(_ value: UInt64) -> String { Binary.Base.`62`.standard.text(of: value) }

        public func gmp(_ value: UInt64) -> String { Binary.Base.`62`.gmp.text(of: value) }

        public func inverted(_ value: UInt64) -> String { Binary.Base.`62`.inverted.text(of: value) }
    }
#endif
