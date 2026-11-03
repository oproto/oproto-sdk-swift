// swift-tools-version: 6.2
//
// Package.swift is the manifest of a Swift package (like package.json for npm or a
// .csproj for C#). Swift Package Manager (SwiftPM) reads it to learn what to build
// and which dependencies to download. Users add this package to their own project by
// pointing SwiftPM at the Git repository and a version tag.
//
// The comment on the first line is required: it states the minimum Swift version
// (6.2) needed to read this manifest. Apple's runtime library below also needs 6.2.

import PackageDescription

let package = Package(
    // Name of the package as SwiftPM sees it.
    name: "OprotoSdkPublic",

    // Minimum OS versions when running on Apple platforms. These are the minimums of
    // Apple's swift-openapi-runtime library. On Linux there is no such restriction.
    platforms: [
        .macOS(.v10_15),
        .iOS(.v13),
        .tvOS(.v13),
        .watchOS(.v6),
        .visionOS(.v1),
    ],

    // "Products" are what other packages can depend on. This package offers one library.
    products: [
        .library(name: "OprotoSdkPublic", targets: ["OprotoSdkPublic"])
    ],

    // Third-party packages that this package uses (all from Apple).
    dependencies: [
        // Support code that the generated client calls at runtime.
        .package(url: "https://github.com/apple/swift-openapi-runtime", from: "1.13.0"),
        // Sends the HTTP requests using URLSession (Apple's built-in HTTP client).
        .package(url: "https://github.com/apple/swift-openapi-urlsession", from: "1.4.0"),
        // Adds the "generate-documentation" command (DocC) used by CI to build the docs website.
        // It is only used when generating documentation; it adds nothing to the compiled library.
        .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.4.0"),
    ],

    // "Targets" are units of code. The generator itself is NOT a dependency here:
    // it is run by scripts/swift-generate.sh and its output is committed under
    // Sources/OprotoSdkPublic/Generated/.
    targets: [
        .target(
            name: "OprotoSdkPublic",
            dependencies: [
                .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
                .product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession"),
            ]
            // All .swift files under Sources/OprotoSdkPublic/ are compiled automatically,
            // including the Generated/ and Authentication/ folders.
        ),
        // Unit tests for the hand-written authentication code. Run with `swift test`.
        .testTarget(
            name: "OprotoSdkPublicTests",
            dependencies: ["OprotoSdkPublic"]
        ),
    ]
)
