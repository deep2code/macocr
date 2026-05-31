// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "my-ocr",
    platforms: [
        .macOS(.v14)  // macOS Sonoma or later for latest Vision framework features
    ],
    products: [
        .executable(
            name: "my-ocr",
            targets: ["my-ocr"]
        )
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "my-ocr"
        ),
        .testTarget(
            name: "my-ocrTests",
            dependencies: ["my-ocr"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
