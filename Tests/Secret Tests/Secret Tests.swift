import Byte
import FIPS_180_4
import Secret
import Testing

@Suite
struct `Secret Tests` {
    struct Counter: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            return state
        }
    }

    @Test
    func `a secret is 32 bytes`() {
        var generator = Counter(state: 1)
        #expect(Secret(using: &generator).bytes.count == 32)
    }

    @Test
    func `its text is 43 base64url characters without padding`() {
        var generator = Counter(state: 1)
        let text = Secret(using: &generator).encoded
        #expect(text.utf8.count == 43)
        #expect(text.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" })
    }

    @Test
    func `reading its text gives the same bytes`() {
        var generator = Counter(state: 7)
        let secret = Secret(using: &generator)
        #expect(Secret(encoded: secret.encoded)?.bytes == secret.bytes)
    }

    @Test
    func `reading refuses padding, another length and another alphabet`() {
        var generator = Counter(state: 7)
        let text = Secret(using: &generator).encoded
        #expect(Secret(encoded: text + "=") == nil)
        #expect(Secret(encoded: String(text.dropLast())) == nil)
        #expect(Secret(encoded: text + "AAAA") == nil)
        #expect(Secret(encoded: "+" + text.dropFirst()) == nil)
    }

    @Test
    func `its digest is the SHA-256 of its bytes`() {
        var generator = Counter(state: 3)
        let secret = Secret(using: &generator)
        #expect(secret.digest == NIST.FIPS.`180`.`4`.SHA256.digest(secret.bytes))
        #expect(secret.digest.count == 32)
    }

    @Test
    func `two draws give two secrets`() {
        var generator = Counter(state: 3)
        let first = Secret(using: &generator)
        let second = Secret(using: &generator)
        #expect(first.bytes != second.bytes)
        #expect(first.digest != second.digest)
    }

    @Test
    func `a secret equals the secret read back from its text, and no other`() {
        var generator = Counter(state: 7)
        let secret = Secret(using: &generator)
        let other = Secret(using: &generator)
        #expect(Secret(encoded: secret.encoded) == secret)
        #expect(secret != other)
        #expect(Set([secret, other, secret]).count == 2)
    }
}
