// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "secret",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Secret", targets: ["Secret"])
    ],
    traits: [
        .trait(name: "Form", description: "The form coding of a token, as its text"),
        .trait(name: "JSON", description: "The JSON coding of a token, as its text"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/form", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main"),
    ],
    targets: [
        .target(
            name: "Secret",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Form", package: "form", condition: .when(traits: ["Form"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
            ]
        ),
        .testTarget(
            name: "Secret Tests",
            dependencies: [
                .target(name: "Secret"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Form", package: "form", condition: .when(traits: ["Form"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
