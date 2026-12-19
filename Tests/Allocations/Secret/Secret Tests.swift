#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Secret
    import Testing

    extension Allocations {
        static let secret = Secret(encoded: "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8")!
        static let other = Secret(encoded: "HwECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8")!

        @Test
        func `Secret.init(using:) keeps its bytes`() {
            var generator = SystemRandomNumberGenerator()
            Self.record("Secret.init(using:)", expected: 1) { Benchmark.consume(Secret(using: &generator)) }
        }

        @Test
        func `Secret.digest hashes its bytes`() {
            Self.record("Secret.digest", expected: 0) { Benchmark.consume(Self.secret.digest) }
        }

        @Test
        func `Secret.encoded writes its bytes as a string`() {
            Self.record("Secret.encoded", expected: 1) { Benchmark.consume(Self.secret.encoded) }
        }

        @Test
        func `Secret.==(_:_:) compares the bytes`() {
            Self.record("Secret.==(_:_:)", expected: 0) { Benchmark.consume(Self.secret == Self.other) }
        }

        @Test
        func `Secret.hash(into:) combines the bytes`() {
            Self.record("Secret.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Self.secret.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }
    }
#endif
