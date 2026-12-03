// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "TuckerDrawer",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "TuckerDrawer", targets: ["TuckerDrawer"])
    ],
    targets: [
        .target(name: "TuckerDrawer"),
        .testTarget(name: "TuckerDrawerTests", dependencies: ["TuckerDrawer"]),
    ]
)
