// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// Keep the ExponeaSDK version equal to `ios/exponea.podspec`, to the `exponea-ios-sdk`
// package reference of the notification extensions in `example/ios/Runner.xcodeproj`, and to
// the `:tag` in `example/ios/Podfile` and the Podfile snippets in the docs.
let package = Package(
    name: "exponea",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "exponea", targets: ["exponea"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/exponea/exponea-ios-sdk", exact: "5.1.0"),
        .package(url: "https://github.com/Flight-School/AnyCodable", .upToNextMinor(from: "0.6.3"))
    ],
    targets: [
        .target(
            name: "exponea",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "ExponeaSDK", package: "exponea-ios-sdk"),
                .product(name: "AnyCodable", package: "AnyCodable")
            ]
        )
    ]
)
