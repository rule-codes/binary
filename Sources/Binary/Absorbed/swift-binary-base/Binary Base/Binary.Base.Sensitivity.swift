#if Base
    extension Binary.Base {

        @frozen public enum Sensitivity: Hashable {

            case matched

            case ignored
        }
    }

    extension Binary.Base.Sensitivity {

        func twin(of symbol: UInt8) -> UInt8? {
            switch (self, symbol) {
            case (.ignored, 0x41...0x5A), (.ignored, 0x61...0x7A): symbol ^ 0x20
            default: nil
            }
        }
    }
#endif
