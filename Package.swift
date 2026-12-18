// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "swift-settings-ui",
    platforms: [.macOS(.v15), .iOS(.v18)],
    products: [.library(name: "SettingsUI", targets: ["SettingsUI"])],
    dependencies: [
        .package(url: "https://github.com/gabriel/swift-forms-ui.git", from: "0.1.0"),
        .package(url: "https://github.com/gabriel/swiftui-snapshot-testing", from: "0.1.13")
    ],
    targets: [
        .target(
            name: "SettingsUI",
            dependencies: [.product(name: "FormsUI", package: "swift-forms-ui")]
        ),
        .testTarget(
            name: "SettingsUITests",
            dependencies: [
                "SettingsUI",
                .product(name: "SwiftUISnapshotTesting", package: "swiftui-snapshot-testing")
            ],
            exclude: ["__Snapshots__"]
        )
    ]
)
