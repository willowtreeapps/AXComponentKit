# ``AXComponentKit``

Type-safe screen models and composable navigation for XCTest UI automation.

## Overview

AXComponentKit adds a type-safe, composable layer on top of XCTest UI automation. Declare your screens and interactive components as Swift types. Your UI tests use those types to locate elements, verify screen transitions, and report clear errors when expectations fail.

The package has three library products:

- **AXComponentKit** — ships with your app target. Contains the `AXScreen` protocol, component types (`AXComponent`, `AXDynamicComponent`, `AXScrollView`), and view modifiers that wire components into the accessibility tree.
- **AXComponentKitTestSupport** — added to your UI test target only. Contains `AXScreenNavigator`, element-querying helpers, and the composable navigation primitives.
- **AXComponentKitMacroSupport** — optional `@AXScreen` macro. Add it to every target that compiles macro-based screen models.

### Getting Started

- <doc:Philosophy>
- <doc:ScreenModels>
- <doc:IntegratingWithViews>
- [Writing tests](https://willowtreeapps.github.io/AXComponentKit/testing/documentation/axcomponentkittestsupport/)

### Adding to Your Project

Add AXComponentKit via Swift Package Manager. In Xcode, choose **File › Add Package Dependencies…** and enter the repository URL. Then:

1. Add **AXComponentKit** to your app target.
2. Add **AXComponentKitTestSupport** to your UI test target only — never to the app target, as it links against XCTest.
3. If you use `@AXScreen`, add **AXComponentKitMacroSupport** to each target that compiles those models.

In `Package.swift`, include `AXComponentKitMacroSupport` only for targets that compile `@AXScreen` models. In this example, both targets compile the models.

```swift
dependencies: [
    .package(url: "https://github.com/willowtreeapps/AXComponentKit.git", from: "2.0.0"),
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "AXComponentKit", package: "AXComponentKit"),
            .product(name: "AXComponentKitMacroSupport", package: "AXComponentKit"),
        ]
    ),
    .testTarget(
        name: "MyAppUITests",
        dependencies: [
            .product(name: "AXComponentKitTestSupport", package: "AXComponentKit"),
            .product(name: "AXComponentKitMacroSupport", package: "AXComponentKit"),
        ]
    ),
]
```

