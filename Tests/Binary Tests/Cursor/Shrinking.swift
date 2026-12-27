#if Cursor
    import Byte
    import Span

    struct Shrinking: Span.`Protocol` {
        private final class State {
            var isShrunk = false
        }

        private let whole: [Byte]

        private let less: [Byte] = [Byte(bitPattern: 1)]

        private let state = State()

        init(_ bytes: [Byte]) { whole = bytes }

        var span: Swift::Span<Byte> {
            @_lifetime(borrow self)
            get { if state.isShrunk { less.span } else { whole.span } }
        }

        func shrink() { state.isShrunk = true }
    }
#endif
