// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "StosGCController",
    products: [
        .library(
            name: "StosGCController",
            targets: ["StosGCController"]
        ),
        .library(
            name: "StosGCControllerSwiftUI",
            targets: ["StosGCControllerSwiftUI"]
        ),
    ],
    targets: [
        .target(
            name: "StosGCController"
        ),
        .target(
            name: "StosGCControllerSwiftUI",
            dependencies: ["StosGCController"]
        ),
    ]
)
