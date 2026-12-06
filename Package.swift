// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "swift-settings-ui",
    platforms: [.macOS(.v15)],
    products: [.library(name: "SettingsUI", targets: ["SettingsUI"])],
    targets: [.target(name: "SettingsUI")]
)
