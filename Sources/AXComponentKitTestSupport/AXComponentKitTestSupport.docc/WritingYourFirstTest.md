# ``AXComponentKitTestSupport``

Writing your first UI test

## Overview

Once your screen models and view modifiers are in place, AXComponentKit's built-in existence checks and composable navigators make UI tests shorter and easier to maintain.

### Create a Test Case

Group tests by starting screen, or split complex screens into feature-focused test classes. Override `setUp() async throws` to launch the app and navigate to that starting screen before each test.

```swift
@MainActor
final class SecondTabScreenTests: XCTestCase {
    override func setUp() async throws {
        XCUIApplication.automationLaunch()
        try await FirstTabScreen.navigator.navigate(toTab: \.second)
    }
}
```

Here, `XCUIApplication.automationLaunch()` sets the runner argument and launches the app. The navigator then switches from the first tab to the second.

### Write a Test

`SecondTabScreen` displays a numbered list (`1 ... 1000`). Each row uses an `AXDynamicComponent<Int>` identifier. This test taps item 3.

```swift
@MainActor
final class SecondTabScreenTests: XCTestCase {
    override func setUp() async throws {
        XCUIApplication.automationLaunch()
        try await FirstTabScreen.navigator.navigate(toTab: \.second)
    }

    func testCanTapSpecificRow() async throws {
        let row = try await SecondTabScreen.element(\.rowItem, value: 3)
        row.tap()
    }
}
```

> Tip: Use `tap(_:value:)` to query and tap in one call.
>
> ```swift
> try await SecondTabScreen.tap(\.rowItem, value: 3)
> ```

> Note: `try await SecondTabScreen.element(\.rowItem, value: 3)` waits for the row to exist and throws before tapping if it does not appear.

### Query When the Value Is Unknown

When the exact dynamic value is unknown at test time, use `firstElement(anyOf:)` to find the first element whose identifier starts with the component's prefix followed by `_`. This works well for lists of items returned by a server.

```swift
func testCanTapFirstRow() async throws {
    let row = try await SecondTabScreen.firstElement(anyOf: \.rowItem)
    row.tap()
}
```

Or combine the query and tap into a single call:

```swift
func testCanTapFirstRow() async throws {
    try await SecondTabScreen.tapFirst(anyOf: \.rowItem)
}
```

Both methods wait for the element to exist before interacting with it, following the same safety guarantees as the value-based queries.

If the view uses a custom prefix, supply it when querying. For example, the sample catalog marks sale items with `prefix: "sale"`.

```swift
let item = try await CatalogScreen.firstElement(anyOf: \.featuredItem, prefix: "sale")
```

### Scroll to Off-Screen Elements

Querying item 3 directly assumes the row is already on screen. If it might be off-screen, scroll to the element first. The scroll helper skips scrolling when the element already exists.

See <doc:CustomNavigatorOperations> to build a custom navigator operation that handles scrolling automatically.
