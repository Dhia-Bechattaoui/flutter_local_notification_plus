// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "flutter_local_notification_plus",
    platforms: [
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "flutter_local_notification_plus",
            targets: ["flutter_local_notification_plus"]
        ),
    ],
    dependencies: [
        // Add any Swift dependencies here if needed
    ],
    targets: [
        .target(
            name: "flutter_local_notification_plus",
            dependencies: [],
            path: "Classes"
        ),
        .testTarget(
            name: "flutter_local_notification_plusTests",
            dependencies: ["flutter_local_notification_plus"],
            path: "Tests"
        ),
    ]
)
