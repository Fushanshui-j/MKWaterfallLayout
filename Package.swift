// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKWaterfallLayout",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKWaterfallLayout", targets: ["MKWaterfallLayout"])],
    dependencies: [],
    targets: [
        .target(name: "MKWaterfallLayout", dependencies: [], path: "MKWaterfallLayout/Classes")
    ]
)
