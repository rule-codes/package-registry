// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "swift-package-registry",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Package Registry", targets: ["Package Registry"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/email", branch: "main", traits: ["JSON"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros", "IETF_RFC_3339", "IETF_RFC_3986"]),
        .package(url: "https://github.com/rule-codes/package", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Package Registry",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Email", package: "email"),
                .product(name: "Email JSON", package: "email"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON IETF RFC 3339", package: "json"),
                .product(name: "JSON IETF RFC 3986", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Package", package: "package"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .testTarget(
            name: "Package Registry Tests",
            dependencies: [
                .target(name: "Package Registry"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Email", package: "email"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "JSON", package: "json"),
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
