internal import ASCII
public import Byte
public import FIPS_180_4
internal import IETF_RFC_4648

public struct Secret {
    public let bytes: [Byte]

    public init(using generator: inout some RandomNumberGenerator) {
        var bytes: [Byte] = []
        bytes.reserveCapacity(Self.count)
        for _ in 0..<Self.count / 8 {
            let word = generator.next()
            for shift in stride(from: 0, to: 64, by: 8) {
                bytes.append(Byte(bitPattern: UInt8(truncatingIfNeeded: word >> UInt64(shift))))
            }
        }
        self.bytes = bytes
    }
}

extension Secret {
    public var digest: NIST.FIPS.`180`.`4`.Digest {
        NIST.FIPS.`180`.`4`.SHA256.digest(bytes)
    }
}

extension Secret {
    static let count = 32

    public init?(encoded: String) {
        guard !encoded.contains("="),
            let decoded = IETF.RFC.`4648`.Base64.URL.decode(encoded, strictness: .strict),
            decoded.count == Self.count
        else { return nil }
        self.bytes = decoded
    }

    public var encoded: String {
        let codes = IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: .omitted)
        return String(decoding: codes.map(\.underlying), as: UTF8.self)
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
