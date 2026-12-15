# Integrating With Views

How to integrate AXComponentKit with SwiftUI

## Overview

Associate views in your app with their screen models and components using AXComponentKit's view modifiers.

> Note: This guide covers SwiftUI view modifiers. For UIKit views, `UIAccessibilityIdentification` provides an `automationComponent` property for static `AXComponent` values.

## Screen Identifiers

In SwiftUI, apply `.automationScreen(_:)` to the outermost view that represents a screen of content. This simplified example identifies the first tab's root screen.

```swift
struct FirstTabView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Button("Push Detail") {
                    showDetail()
                }
                .automationComponent(\FirstTabScreen.detailButton)
            }
            .automationScreen(FirstTabScreen.self)
        }
    }
}
```

> Note: Apply `.automationScreen(_:)` _inside_ `NavigationStack` when each pushed view represents a separate screen.

AXComponentKit adds a transparent background to your view and assigns the ``AXScreen/screenIdentifier`` as its accessibility identifier. The background is hidden from VoiceOver so it does not introduce an extra focus stop.


## Component Identities

### Static Components

The button uses the `detailButton` identifier from `FirstTabScreen`.

```swift
struct FirstTabView: View {
    var body: some View {
        VStack {
            Button("Push Detail") {
                showDetail()
            }
            .automationComponent(\FirstTabScreen.detailButton)
        }
    }
}
```

### Dynamic Components

Each row on `SecondTabScreen` uses its item number as the dynamic value for `rowItem`.

```swift
struct SecondTabView: View {

    let items = 1 ... 1000

    var body: some View {
        List(items, id: \.self) { item in
            Text("Item \(item)")
                .automationComponent(\SecondTabScreen.rowItem, value: item)
        }
    }
}
```

### Optional Dynamic Values

This example uses an illustrative `Item` model. Each item keeps a stable `id` for SwiftUI's `List`. While `rowIndex` is `nil`, the modifier omits the row's automation identifier.

```swift
struct Item: Identifiable {
    let id: Int
    let title: String
    let rowIndex: Int?
}

struct SecondTabView: View {
    let items: [Item]

    var body: some View {
        List(items) { item in
            Text(item.title)
                .automationComponent(\SecondTabScreen.rowItem, value: item.rowIndex)
        }
    }
}
```

### Prefixed Dynamic Components

Supply a custom prefix to distinguish elements that share a component definition. The identifier takes the form `{prefix}-{componentPrefix}_{value}`.

```swift
Text("Item 3")
    .automationComponent(\SecondTabScreen.rowItem, value: 3, prefix: "featured")
// identifier: "featured-second-tab-dynamic-row_3"
```

### Scroll View Components

Use `.automationScrollView(_:)` to identify the list containing the rows.

```swift
struct SecondTabView: View {

    let items = 1 ... 1000

    var body: some View {
        List(items, id: \.self) { item in
            Text("Item \(item)")
                .automationComponent(\SecondTabScreen.rowItem, value: item)
        }
        .automationScrollView(\SecondTabScreen.table)
    }
}
```

## Animation Suppression

Suppressing animations can make UI tests faster and more reliable. AXComponentKit checks for the `-AXComponentKitRunnerActive` argument set by `XCUIApplication.automationLaunch()` or `XCUIApplication.automationConfigured()`. Plain launches are unaffected.

### SwiftUI Apps

Apply `.automationOptimized()` to your app's root view. During automation it disables SwiftUI transaction animations and calls `AXAutomation.suppressAnimationsIfNeeded()` on platforms that support UIKit.

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .automationOptimized()
        }
    }
}
```

### UIKit and Hybrid Apps

For UIKit or hybrid UIKit/SwiftUI apps, call `AXAutomation.suppressAnimationsIfNeeded()` directly from a main-actor launch method.

```swift
@MainActor
func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {
    AXAutomation.suppressAnimationsIfNeeded()
    return true
}
```

> Note: `suppressAnimationsIfNeeded()` is `@MainActor`-isolated. From nonisolated code, use `Task { @MainActor in … }`. During automation the method disables `UIView` animations globally and sets the layer speed to `100` on each window as it becomes visible, speeding up Core Animation.
