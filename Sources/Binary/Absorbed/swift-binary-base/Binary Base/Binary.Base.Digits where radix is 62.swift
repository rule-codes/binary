#if Base
    extension Binary.Base.Digits where radix == 62 {

        public static var standard: Self { Binary.Base.`62`.standard }

        public static var gmp: Self { Binary.Base.`62`.gmp }

        public static var inverted: Self { Binary.Base.`62`.inverted }

        public static var `default`: Self { .standard }
    }
#endif
