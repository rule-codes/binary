#if Base
    extension Binary.Base.`62` {

        public typealias Alphabet = Binary.Base.Digits<62>

        @usableFromInline
        static let standard = Alphabet(runs: 0x30...0x39, 0x41...0x5A, 0x61...0x7A)

        static let gmp = Alphabet(runs: 0x41...0x5A, 0x61...0x7A, 0x30...0x39)

        static let inverted = Alphabet(runs: 0x30...0x39, 0x61...0x7A, 0x41...0x5A)
    }
#endif
