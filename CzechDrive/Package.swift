// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "CzechDrive",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "CzechDriveLib", targets: ["CzechDriveLib"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "CzechDriveLib",
            path: "CzechDrive",
            exclude: ["CzechDriveApp.swift"],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "CzechDriveTests",
            dependencies: ["CzechDriveLib"],
            path: "Tests"
        ),
    ]
)
