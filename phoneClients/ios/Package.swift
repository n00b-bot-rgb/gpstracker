// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "GPSTracker",
    platforms: [
        .iOS(.v17) // Ensure this matches your Xcode project's minimum deployment target
    ],
    products: [
        .library(
            name: "GPSTracker",
            targets: ["GPSTracker"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/mapbox/mapbox-search-ios.git", exact: "2.36.1"),
        .package(url: "https://github.com/mapbox/mapbox-maps-ios-binary.git", exact: "11.36.1"),
    ],
    targets: [
        .target(
            name: "GPSTracker",
            dependencies: [
                .product(name: "MapboxSearch", package: "mapbox-search-ios"),
                .product(name: "MapboxMaps", package: "mapbox-maps-ios-binary"),
            ],
            path: "GPSTracker" // Ensure this matches the folder containing your source files
        ),
        .testTarget(
            name: "GPSTrackerTests",
            dependencies: ["GPSTracker"],
            path: "GPSTrackerTests"
        ),
    ]
)
