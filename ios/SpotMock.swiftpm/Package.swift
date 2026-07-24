// swift-tools-version: 5.9

// スポット（仮称）UIモック v0.1
// Xcode でこの SpotMock.swiftpm を開き、iPhone シミュレータで実行してください。
// （Swift Playgrounds App パッケージ形式。要件定義 v1.2 / 技術仕様 v0.2 準拠のモック）

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "SpotMock",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "スポット（仮称）",
            targets: ["AppModule"],
            bundleIdentifier: "com.example.spotmock",
            teamIdentifier: "",
            displayVersion: "0.1",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .binoculars),
            accentColor: .presetColor(.green),
            supportedDeviceFamilies: [
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "Sources"
        )
    ]
)
