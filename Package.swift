// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-10025",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 10025",
            targets: ["IETF RFC 10025"]
        ),
        .library(
            name: "IETF RFC 10025 Public Suffix List",
            targets: ["IETF RFC 10025 Public Suffix List"]
        ),
    ],
    traits: [
        .trait(
            name: "PublicSuffixList",
            description: "IETF RFC 10025 Public Suffix List: the cookie store refuses a cookie for a public suffix, by the Public Suffix List"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4291", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5890", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/public-suffix-list", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 10025",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 5890", package: "ietf-rfc-5890"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "IETF RFC 10025 Public Suffix List",
            dependencies: [
                .target(name: "IETF RFC 10025"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123", condition: .when(traits: ["PublicSuffixList"])),
                .product(name: "Public Suffix List", package: "public-suffix-list", condition: .when(traits: ["PublicSuffixList"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["PublicSuffixList"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 10025 Public Suffix List Tests",
            dependencies: [
                .target(name: "IETF RFC 10025 Public Suffix List"),
                .target(name: "IETF RFC 10025"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["PublicSuffixList"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["PublicSuffixList"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 10025 Tests",
            dependencies: [
                .target(name: "IETF RFC 10025"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Time", package: "time"),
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
