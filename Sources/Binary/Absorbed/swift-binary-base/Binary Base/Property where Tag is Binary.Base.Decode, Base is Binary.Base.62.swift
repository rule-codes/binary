#if Base
    public import Byte
    public import Property

    extension Property where Tag == Binary.Base.Decode, Base == Binary.Base.`62` {

        public func callAsFunction(
            _ text: borrowing String,
            alphabet: Binary.Base.`62`.Alphabet
        ) -> UInt64? {
            alphabet.number(of: text)
        }

        public func callAsFunction(_ text: borrowing String) -> UInt64? {
            Binary.Base.`62`.standard.number(of: text)
        }

        public func gmp(_ text: borrowing String) -> UInt64? { Binary.Base.`62`.gmp.number(of: text) }

        public func inverted(_ text: borrowing String) -> UInt64? { Binary.Base.`62`.inverted.number(of: text) }

        @inlinable
        public func digit(_ byte: Byte) -> UInt8? {
            Binary.Base.`62`.standard.decode(byte)
        }

        @inlinable
        public func digit(_ byte: Byte, alphabet: Binary.Base.`62`.Alphabet) -> UInt8? {
            alphabet.decode(byte)
        }

        @inlinable
        public func isValid(_ byte: Byte) -> Bool {
            Binary.Base.`62`.standard.isValid(byte)
        }

        @inlinable
        public func isValid(_ byte: Byte, alphabet: Binary.Base.`62`.Alphabet) -> Bool {
            alphabet.isValid(byte)
        }
    }
#endif
