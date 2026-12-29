// swift-tools-version: 6.2
import PackageDescription

// Draws the pictures on the landing page with Tint itself. See ../README.md.
let package = Package(
    name: "gallery",
    platforms: [.macOS(.v14)],
    dependencies: [.package(name: "Tint", path: "../..")],
    targets: [
        .executableTarget(name: "gallery", dependencies: ["Tint"]),
        // The whole app on the page, here to be sure it builds.
        .executableTarget(name: "counter", dependencies: ["Tint"]),
    ]
)
