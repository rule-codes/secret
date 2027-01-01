public import NIST_FIPS_180

extension Secret {
    public struct Token {
        public let text: String

        public init(_ text: String) {
            self.text = text
        }
    }
}

extension Secret.Token {
    public init(_ secret: Secret) {
        self.init(secret.encoded)
    }
}

extension Secret.Token: RawRepresentable {
    public init(rawValue: String) {
        self.init(rawValue)
    }

    public var rawValue: String { text }
}

extension Secret.Token {
    public var digest: NIST.FIPS.`180`.Digest {
        NIST.FIPS.`180`.SHA256.digest(text.utf8Span.span.bytes)
    }
}

extension Secret.Token: Sendable {}

extension Secret.Token: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.digest == rhs.digest
    }
}

extension Secret.Token: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(digest)
    }
}
