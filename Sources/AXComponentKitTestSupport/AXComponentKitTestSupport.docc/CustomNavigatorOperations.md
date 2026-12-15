# Custom Navigator Operations

Making your own composable operations

Give each navigator operation whatever parameters make your tests clear. The sample app uses this operation to open an item on the second tab.

```swift
extension AXScreenNavigator where Source == SecondTabScreen {
    @discardableResult
    func navigate(
        toItem ordinal: Int,
        file: StaticString = #file,
        line: UInt = #line
    ) async throws -> AXScreenNavigator<DetailScreen> {
        try await navigate(file: file, line: line) { screen in
            try await scroll(to: \.rowItem, value: ordinal, in: \.table, file: file, line: line)
            let rowItem = try await screen.element(\.rowItem, value: ordinal, file: file, line: line)
            rowItem.tap()
        }
    }
}
```

Because `navigate` checks that the source screen exists before running its closure, you can focus on the interactions needed to reach the destination. Here, the row at `ordinal` can be off-screen, so the operation scrolls `.down` (the default) before tapping the row.

> Note: `scroll` moves in one direction only. If a test may start with the list already scrolled past the target, scroll back or start from a known position.

### Calling Navigator Operations

Navigator operations live on `AXScreenNavigator` extensions. `AXComponentKitTestSupport` adds a `navigator` property to `AXScreen` so you can start a chain directly from the screen type.

```swift
// Full form — explicit navigator
try await SecondTabScreen.Navigator().navigate(toItem: 3)

// Preferred short form — using the built-in navigator property
try await SecondTabScreen.navigator.navigate(toItem: 3)
```

### Using the Navigator Extension

With scrolling built into the navigator extension, call `navigate(toItem:)` through `SecondTabScreen.navigator`.

```swift
func testCanNavigateToDetailScreen() async throws {
    try await SecondTabScreen.navigator.navigate(toItem: 3)
}
```

Use the same operation to reach an item farther down the list.

```swift
func testCanScrollDownAndNavigate() async throws {
    try await SecondTabScreen.navigator.navigate(toItem: 80)
}
```
