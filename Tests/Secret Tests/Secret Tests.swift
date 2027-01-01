import Byte
import NIST_FIPS_180
import Secret
import Testing

#if Form
    import Form
#endif

#if JSON
    import JSON
#endif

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
        #expect(secret.digest == NIST.FIPS.`180`.SHA256.digest(secret.bytes))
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

    @Test
    func `a secret that differs in one byte, the first or the last, is another`() throws {
        let zero = try #require(Secret(encoded: String(repeating: "A", count: 43)))
        let first = try #require(Secret(encoded: "B" + String(repeating: "A", count: 42)))
        let last = try #require(Secret(encoded: String(repeating: "A", count: 42) + "E"))
        #expect(zero.bytes == Array(repeating: Byte(bitPattern: 0), count: 32))
        #expect(zero != first)
        #expect(zero != last)
        #expect(first != last)
    }

    @Test
    func `a token's digest is the SHA-256 of its text's UTF-8 bytes`() {
        let token = Secret.Token("rk_0123abcd")
        #expect(token.digest == NIST.FIPS.`180`.SHA256.digest(Array("rk_0123abcd".utf8).map(Byte.init(bitPattern:))))
        #expect(token.digest.count == 32)
    }

    @Test
    func `a token's digest in hex is stable`() {
        #expect(Secret.Token("abc").digest.hex == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        #expect(Secret.Token("").digest.hex == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    }

    @Test
    func `the token of a secret is the secret's text`() {
        var generator = Counter(state: 7)
        let secret = Secret(using: &generator)
        #expect(Secret.Token(secret).text == secret.encoded)
    }

    @Test
    func `two tokens give two digests`() {
        #expect(Secret.Token("first").digest != Secret.Token("second").digest)
    }

    @Test
    func `a token equals a token of the same text, and no other`() {
        #expect(Secret.Token("first") == Secret.Token("first"))
        #expect(Secret.Token("first") != Secret.Token("second"))
        #expect(Set([Secret.Token("first"), Secret.Token("second"), Secret.Token("first")]).count == 2)
    }

    #if JSON
        @Test
        func `a token is written to JSON as its text, and read back from it`() throws {
            let token = Secret.Token("rk_0123abcd")
            let written: [Byte] = try Secret.Token.coder.serialize(token)
            #expect(String(decoding: written, as: UTF8.self) == #""rk_0123abcd""#)
            #expect(try Secret.Token(jsonString: #""rk_0123abcd""#) == token)
        }
    #endif

    #if Form
        @Test(arguments: ["rk_0123abcd", "", "not=base64 url"])
        func `a token is one form value that holds its text as it stands`(text: String) throws {
            var node = Form.Node.empty
            try Secret.Token.fields.serialize(Secret.Token(text), into: &node)
            #expect(try String.fields.parse(&node) == text)
            var written = Form.Node.empty
            try String.fields.serialize(text, into: &written)
            #expect(try Secret.Token.fields.parse(&written) == Secret.Token(text))
        }
    #endif
}
