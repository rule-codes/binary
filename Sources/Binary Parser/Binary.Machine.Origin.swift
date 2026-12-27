#if Parser
    public import Binary
    import Synchronization

    extension Binary.Machine {

        @usableFromInline
        struct Origin: Hashable, Sendable {
            private let number: UInt64

            @usableFromInline
            init() {
                self.number = Self.next.wrappingAdd(1, ordering: .relaxed).oldValue
            }
        }
    }

    extension Binary.Machine.Origin {
        private static let next = Atomic<UInt64>(0)
    }
#endif
