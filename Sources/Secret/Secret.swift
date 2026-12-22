internal import ASCII
public import Byte
internal import Cardinal
internal import IETF_RFC_4648
public import NIST_FIPS_180_4

public struct Secret {
    public let bytes: [Byte]

    public init(using generator: inout some RandomNumberGenerator) {
        self.bytes = .random(count: Self.count, using: &generator)
    }
}

extension Secret {
    public var digest: NIST.FIPS.`180`.`4`.Digest {
        NIST.FIPS.`180`.`4`.SHA256.digest(bytes)
    }
}

extension Secret {
    static let count: Cardinal = 32

    public init?(encoded: String) {
        guard !encoded.contains("="),
            let decoded = IETF.RFC.`4648`.Base64.URL.decode(encoded, strictness: .strict),
            decoded.count == Int(bitPattern: Self.count)
        else { return nil }
        self.bytes = decoded
    }

    public var encoded: String {
        bytes.base64URL.encoded(padding: .omitted)
    }
}

extension Secret: Sendable {}

extension Secret: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard lhs.bytes.count == rhs.bytes.count else { return false }
        var difference: UInt8 = 0
        for index in lhs.bytes.indices {
            difference |= lhs.bytes[index].bitPattern ^ rhs.bytes[index].bitPattern
        }
        return difference == 0
    }
}

extension Secret: Hashable {
    public func hash(into hasher: inout Hasher) {
        for byte in bytes {
            hasher.combine(byte.bitPattern)
        }
    }
}
