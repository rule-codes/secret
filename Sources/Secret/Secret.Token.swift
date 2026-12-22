public import NIST_FIPS_180_4

extension Secret {
    public struct Token {
        public let text: String

        public init(_ text: String) {
            self.text = text
        }
    }
}

extension Secret.Token {
    public var digest: NIST.FIPS.`180`.`4`.Digest {
        NIST.FIPS.`180`.`4`.SHA256.digest(text.utf8Span.span.bytes)
    }
}

extension Secret.Token: Sendable {}
