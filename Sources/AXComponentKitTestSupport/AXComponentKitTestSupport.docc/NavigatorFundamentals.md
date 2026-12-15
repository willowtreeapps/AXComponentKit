# Navigator Fundamentals
How tests move from one place to another

``AXScreenNavigator`` handles navigation in a UI automation test. Its generic parameter is the source screen, a type that conforms to `AXScreen`. Here is a navigator starting at the first tab in the sample app.
```swift
let navigator = AXScreenNavigator<FirstTabScreen>()
```

`AXComponentKitTestSupport` also provides a `navigator` property on `AXScreen`, which is the preferred shorthand.

```swift
let navigator = FirstTabScreen.navigator // AXScreenNavigator<FirstTabScreen>
```

Calling `FirstTabScreen.Navigator()` or `AXScreenNavigator<FirstTabScreen>()` is equivalent.

The sample app uses the first tab's navigator to switch to the second tab.

```swift
try await FirstTabScreen.navigator.navigate(toTab: \.second)
```

The operation returns a navigator for the destination screen. You can chain operations to switch tabs and open the third item in the list.

```swift
try await FirstTabScreen.navigator
    .navigate(toTab: \.second) // AXScreenNavigator<SecondTabScreen>
    .navigate(toItem: 3)      // AXScreenNavigator<DetailScreen>
```

### Adding New Navigator Operations

Add operations to ``AXScreenNavigator`` with extensions constrained to a specific `Source` screen. Operations defined for `SecondTabScreen` are unavailable on a navigator starting at `FirstTabScreen`.

```swift
extension AXScreenNavigator where Source == SecondTabScreen {
    // Add operations for the second tab here.
}
```

> Warning: When adding new `AXScreenNavigator` extensions, be sure they are being added to your UI testing target ONLY. `AXScreenNavigator` relies on the `XCTest` framework, which is not available for standard application code.

#### Anatomy of an Operation

This simplified version of `navigate(toItem:)` shows each piece of a navigator operation.

```swift
extension AXScreenNavigator where Source == SecondTabScreen {
    @discardableResult /*1️⃣*/
    func navigate(
        toItem index: Int, /*2️⃣*/
        file: StaticString = #file, /*3️⃣*/
        line: UInt = #line
    ) async /*4️⃣*/ throws /*5️⃣*/ -> AXScreenNavigator<DetailScreen> {
        try await navigate(file: file, line: line) /*6️⃣*/ { screen in
            try await screen.tap(\.rowItem, value: index, file: file, line: line)
        }
    }
}
```

- 1️⃣ `@discardableResult` lets callers ignore the returned navigator at the end of a chain.

```swift
let nav = SecondTabScreen.navigator
try await nav.navigate(toItem: 3)
```

- 2️⃣ The target row is an `AXDynamicComponent<Int>`, so the operation takes `index` to locate it.

- 3️⃣ Forward `file` and `line` to include the original caller's location in the error message. XCTest records an error that escapes a throwing test. You can catch it to recover from an expected missing element.

- 4️⃣ Navigator operations are `async` because they wait for screens and elements to appear. Use `await` at the call site to make those waits explicit. See the Swift guide to [concurrency](https://docs.swift.org/swift-book/LanguageGuide/Concurrency.html).

- 5️⃣ Navigator operations `throw` on failure. Let the error escape the test to stop immediately when a screen or element is missing, regardless of [continueAfterFailure](https://developer.apple.com/documentation/xctest/xctestcase/1496260-continueafterfailure).

- 6️⃣ Wrap the UI actions in `navigate(...)` so AXComponentKit verifies both the source and destination screens and returns the destination navigator. Swift infers the destination from the return type. You can also specify it explicitly with `navigate(to: DetailScreen.self, ...)`.

```swift
extension AXScreenNavigator where Source == SecondTabScreen {
    @discardableResult
    func navigate(
        toItem index: Int,
        file: StaticString = #file,
        line: UInt = #line
    ) async throws -> AXScreenNavigator<DetailScreen> {
        return try await navigate(to: DetailScreen.self, file: file, line: line) { screen in
            try await screen.tap(\.rowItem, value: index, file: file, line: line)
        }
    }
}
```

#### Xcode Code Snippet

Save this template as an [Xcode snippet](https://sarunw.com/posts/how-to-create-code-snippets-in-xcode/) to reuse it for new operations.

```swift
extension AXScreenNavigator where Source == <#Source#> {
    @discardableResult
    func navigate(
        file: StaticString = #file,
        line: UInt = #line
    ) async throws -> AXScreenNavigator<<#Destination#>> {
        try await navigate(file: file, line: line) { screen in
            <#Body#>
        }
    }
}
```
