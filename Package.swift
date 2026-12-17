// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "WaterfallLayout",
    platforms: [.iOS(.v16)],
    products: [.library(name: "WaterfallLayout", targets: ["WaterfallLayout"])],
    dependencies: [],
    targets: [
        .target(name: "WaterfallLayout", dependencies: [])
    ]
)
