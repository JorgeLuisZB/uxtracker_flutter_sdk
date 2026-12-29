// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "cluphy_flutter_sdk",
    platforms: [
        .iOS("13.0"),
    ],
    products: [
        .library(name: "cluphy-flutter-sdk", targets: ["cluphy_flutter_sdk"]),
    ],
    dependencies: [
        // Flutter creates this package next to the plugin when it builds the app.
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/JorgeLuisZB/cluphy-ios-sdk.git", exact: "1.0.0-beta.3"),
    ],
    targets: [
        .target(
            name: "cluphy_flutter_sdk",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "CluphySDK", package: "cluphy-ios-sdk"),
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy"),
            ]
        ),
    ]
)
