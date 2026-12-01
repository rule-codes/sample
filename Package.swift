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
        .library(name: "Sample", targets: ["Sample"]),

        .library(name: "Sample Foundation Integration", targets: ["Sample Foundation Integration"]),
        .library(name: "Sample Test Support", targets: ["Sample Test Support"]),
    ],
    dependencies: [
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
            ],
            path: "Sources/Sample"
        ),

        .target(
            name: "Sample Foundation Integration",
            dependencies: [
                .target(name: "Sample")
            ],
            path: "Sources/Sample Foundation Integration"
        ),
        .target(
            name: "Sample Test Support",
            dependencies: [
                .target(name: "Sample")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Sample Tests",
            dependencies: [
                .product(name: "Algebra", package: "algebra"),
                .product(name: "Time", package: "time"),
                .target(name: "Sample"),
                .target(name: "Sample Test Support"),
            ],
            path: "Tests/Sample Tests"
        ),
        .testTarget(
            name: "Consolidated Sample Comparison Tests",
            dependencies: [

                .target(name: "Sample"),
                .product(name: "Order", package: "order"),
            ],
            path: "Tests/Consolidated swift-sample-comparison"
        ),
        .testTarget(
            name: "Consolidated Sample Order Tests",
            dependencies: [.target(name: "Sample"), .product(name: "Order", package: "order")],
            path: "Tests/Consolidated swift-sample-order"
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
