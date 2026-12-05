// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sample",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Sample", targets: ["Sample"])
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/order",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/algebra",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/witness",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Sample",
            dependencies: [
                .product(name: "Time", package: "time"),
                .product(name: "Witness", package: "witness"),
                .product(name: "Algebra", package: "algebra"),
                .product(name: "Order", package: "order"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Sources/Sample"
        ),
        .testTarget(
            name: "Sample Tests",
            dependencies: [
                .product(name: "Algebra", package: "algebra"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Order", package: "order"),
                .product(name: "Time", package: "time"),
                .target(name: "Sample"),
            ],
            path: "Tests/Sample Tests"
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
