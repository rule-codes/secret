#if JSON
    public import JSON

    extension Secret.Token: JSON.Coded, RawRepresentable {
        public init(rawValue: String) {
            self.init(rawValue)
        }

        public var rawValue: String { text }
    }
#endif
