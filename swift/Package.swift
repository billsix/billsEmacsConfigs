// swift-tools-version:6.1
import PackageDescription

let package: Package = Package(
  name: "texexptopng",
  dependencies: [
    .package(url: "https://github.com/apple/swift-argument-parser", exact: "1.8.2")
  ],
  targets: [
    .executableTarget(
      name: "texExpToPng",
      dependencies: [
        .product(name: "ArgumentParser", package: "swift-argument-parser")
      ],
      swiftSettings: [.unsafeFlags(["-warnings-as-errors"])]
    )
  ]
)
