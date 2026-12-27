#if Base
    public import Byte

    extension Binary.Base {

        public struct Digits<let radix: Int>: Sendable {

            @usableFromInline
            let symbols: Symbols

            private init(_ symbols: Symbols) { self.symbols = symbols }
        }
    }

    extension Binary.Base.Digits {

        public init?(_ symbols: [Byte]) {
            guard symbols.count == radix, 2...255 ~= radix else { return nil }
            self.init(Binary.Base.Symbols(symbols))
            for (digit, symbol) in symbols.enumerated() where decode(symbol) != UInt8(truncatingIfNeeded: digit) {
                return nil
            }
        }

        init(runs: ClosedRange<UInt8>...) {
            self.init(Binary.Base.Symbols(runs.joined().lazy.map(Byte.init(bitPattern:))))
        }
    }

    extension Binary.Base.Digits {

        @inlinable
        public func encode(_ digit: UInt8) -> Byte? {
            Int(digit) < radix ? symbols.symbols[Int(digit)] : nil
        }

        @inlinable
        public func decode(_ symbol: Byte) -> UInt8? {
            let digit = symbols.values[Int(symbol.bitPattern)]
            return digit == .max ? nil : digit
        }

        @inlinable
        public func isValid(_ symbol: Byte) -> Bool { decode(symbol) != nil }
    }

    extension Binary.Base.Digits {

        @inline(__always)
        func text(of number: UInt64) -> String {
            let base = UInt64(Swift.max(radix, 2))
            var rest = number
            var text: [Byte] = []
            text.reserveCapacity(UInt64.bitWidth)
            repeat {
                text.append(symbols.symbols[Int(UInt8(truncatingIfNeeded: rest % base))])
                rest /= base
            } while rest > 0
            text.reverse()
            return String(decoding: text, as: UTF8.self)
        }

        @inline(__always)
        func number(of text: borrowing String) -> UInt64? {
            let base = UInt64(Swift.max(radix, 2))
            var number: UInt64 = 0
            for unit in text.utf8 {
                guard let digit = decode(Byte(bitPattern: unit)) else { return nil }
                let (shifted, overflow) = number.multipliedReportingOverflow(by: base)
                let (sum, carry) = shifted.addingReportingOverflow(UInt64(digit))
                if overflow || carry { return nil }
                number = sum
            }
            return number
        }
    }

    extension Binary.Base.Digits: Hashable {

        public static func == (lhs: Self, rhs: Self) -> Bool {
            let (left, right) = (lhs.symbols.symbols, rhs.symbols.symbols)
            for digit in 0..<256 where left[digit] != right[digit] { return false }
            return true
        }

        public func hash(into hasher: inout Hasher) {
            for digit in 0..<256 { hasher.combine(symbols.symbols[digit]) }
        }
    }
#endif
