// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "uxtracker_flutter_sdk",
    platforms: [
        .iOS("13.0"),
    ],
    products: [
        .library(name: "uxtracker-flutter-sdk", targets: ["uxtracker_flutter_sdk"]),
    ],
    dependencies: [
        // Flutter creates this package next to the plugin when it builds the app.
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/JorgeLuisZB/uxtracker-ios-sdk.git", exact: "1.0.0-beta.1"),
    ],
    targets: [
        .target(
            name: "uxtracker_flutter_sdk",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "UxTrackerSDK", package: "uxtracker-ios-sdk"),
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy"),
            ]
        ),
    ]
)
