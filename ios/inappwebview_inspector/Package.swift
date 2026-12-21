// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "inappwebview_inspector",
  platforms: [
    .iOS("12.0")
  ],
  products: [
    .library(name: "inappwebview-inspector", targets: ["inappwebview_inspector"])
  ],
  dependencies: [],
  targets: [
    .target(
      name: "inappwebview_inspector",
      dependencies: [],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
