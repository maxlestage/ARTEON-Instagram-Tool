// swift-tools-version: 6.0

// Les tests de l'application sans Mac : `swift test` dans ios/. Seuls les fichiers qui
// n'utilisent que Foundation sont compilés ici ; l'application entière l'est par Xcode
// (project.yml, sur un Mac de GitHub).

import PackageDescription

let package = Package(
    name: "Studio",
    targets: [
        .target(name: "Studio", path: "Studio", exclude: ["Ressources", "Assets.xcassets"], sources: ["Modele.swift", "Langue.swift", "Depot.swift"]),
        .testTarget(name: "StudioTests", dependencies: ["Studio"], path: "Tests"),
    ],
    swiftLanguageModes: [.v6]
)
