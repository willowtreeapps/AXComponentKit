# AXComponentKit

A modular, protocol-oriented UI testing framework for iOS that works in concert with XCTest. AXComponentKit provides typed screen models, composable navigation, and element querying abstractions that make UI tests more reliable, readable, and maintainable.

## Features

- **Screen models** — define screens as lightweight structs with typed component properties
- **Composable navigation** — chain navigators with compile-time safety across screen boundaries
- **Element querying** — type-safe element lookup with guaranteed-existence, assumed-existence, and first-match-by-prefix variants
- **Tab bar navigation** — protocol-based tab switching with `AXTabBarNavigable`
- **Scroll-to-element** — directional scroll helpers with timeout and failure reporting
- **Animation suppression** — automatic UIKit, Core Animation, and SwiftUI animation disabling for test runs
- **`@AXScreen` macro** — optional syntactic sugar that auto-generates `screenIdentifier` from type names
- **Swift 6 ready** — full strict concurrency compliance

## Installing 2.0.0

AXComponentKit is distributed as a Swift Package with three products:

```swift
dependencies: [
    .package(url: "https://github.com/willowtreeapps/AXComponentKit", from: "2.0.0"),
]
```

| Product | Purpose | Link to |
|---------|---------|---------|
| `AXComponentKit` | Screen models, components, view modifiers | App target |
| `AXComponentKitTestSupport` | Navigators, element queries, test helpers | UI test target |
| `AXComponentKitMacroSupport` | `@AXScreen` macro (optional, adds swift-syntax) | Any target that compiles macro-based screen models |

## Quick Start

### 1. Define a screen model

```swift
import AXComponentKit
import AXComponentKitMacroSupport  // optional, for @AXScreen

@AXScreen
struct LoginScreen {
    let usernameField: AXComponent = "login-username-field"
    let passwordField: AXComponent = "login-password-field"
    let submitButton: AXComponent = "login-submit-button"
}
```

If your app and tests import a shared module, declare the screen and its components `public` (or `package` within a package). For these screens, `@AXScreen` generates a matching `screenIdentifier` and an accessible `init()` when all stored properties have defaults and the struct declares no initializer. Supply your own `init()` for custom setup.

Names like `Login2FA` become `login-2-fa`. Use `@AXScreen(identifier: "login")` to pin the identifier to a string literal.

Without the macro:

```swift
struct LoginScreen: AXScreen {
    static let screenIdentifier = "login-screen"
    let usernameField: AXComponent = "login-username-field"
    let passwordField: AXComponent = "login-password-field"
    let submitButton: AXComponent = "login-submit-button"
}
```

### 2. Apply modifiers in your views

```swift
struct LoginView: View {
    var body: some View {
        VStack {
            TextField("Username", text: $username)
                .automationComponent(\LoginScreen.usernameField)
            SecureField("Password", text: $password)
                .automationComponent(\LoginScreen.passwordField)
            Button("Sign In") { login() }
                .automationComponent(\LoginScreen.submitButton)
        }
        .automationScreen(LoginScreen.self)
    }
}
```

### 3. Write navigator extensions

```swift
import AXComponentKitTestSupport

extension AXScreenNavigator where Source == LoginScreen {
    @discardableResult
    func login(
        file: StaticString = #file,
        line: UInt = #line
    ) async throws -> AXScreenNavigator<HomeScreen> {
        try await navigate(file: file, line: line) { screen in
            try await screen.tap(\.submitButton)
        }
    }
}
```

### 4. Write tests

```swift
@MainActor
final class LoginTests: XCTestCase {
    override func setUp() async throws {
        XCUIApplication.automationLaunch()
    }

    func testCanLogin() async throws {
        try await LoginScreen.exists()
        try await LoginScreen.navigator.login()
        try await HomeScreen.exists()
    }
}
```

## Animation Suppression

AXComponentKit automatically suppresses animations during test runs to improve speed and reliability.

**App side** — add one modifier at your root view:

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

For UIKit apps, call from your AppDelegate:

```swift
AXAutomation.suppressAnimationsIfNeeded()
```

**Test side** — use `automationLaunch()` instead of `launch()`:

```swift
override func setUp() async throws {
    XCUIApplication.automationLaunch()
}
```

This sets the `-AXComponentKitRunnerActive` launch argument. With plain `XCUIApplication().launch()`, screen and component identifiers still work and animations stay enabled.

## Dynamic Components

For elements identified at runtime (list rows, category cards, etc.), use `AXDynamicComponent`:

```swift
@AXScreen
struct CatalogScreen {
    let categoryCard: AXDynamicComponent<String> = "catalog-category"
    let itemRow: AXDynamicComponent<Int> = "catalog-item"
}
```

Query them with a value:

```swift
try await CatalogScreen.element(\.categoryCard, value: "electronics")
try await CatalogScreen.element(\.itemRow, value: 42)
```

When the value may be nil (e.g. during loading states), pass an optional to suppress the identifier entirely:

```swift
Text(item.name)
    .automationComponent(\CatalogScreen.categoryCard, value: item.slug)
```

If you need to distinguish elements that share a component definition, supply a custom prefix:

```swift
Text(item.name)
    .automationComponent(\CatalogScreen.categoryCard, value: item.slug, prefix: "featured")
// identifier: "featured-catalog-category_electronics"
```

When the exact dynamic value isn't known at test time, query for the first matching element by prefix:

```swift
let card = try await CatalogScreen.firstElement(anyOf: \.categoryCard)
card.tap()

// Or as a single call:
try await CatalogScreen.tapFirst(anyOf: \.categoryCard)

// Match the custom prefix used by the view above.
try await CatalogScreen.tapFirst(anyOf: \.categoryCard, prefix: "featured")
```

First-match queries include the underscore separating the component name and value. A query for `card` matches `card_1` and skips `card-detail_1`. Use a nonempty prefix for first-match queries. If the component and custom prefixes are both empty, the query throws. Use an exact lookup for a value that resolves to an identifier without a separator.

Custom types can conform to `AXIdentifierConvertible` (or its refinement `AXDynamicValue`) for use as dynamic values.

## Upgrading from 1.x

Version 2.0 raises the minimum to Swift 6, Xcode 16, and iOS 16 (or macOS 13). It also changes navigation and dynamic component APIs. See the [2.0 migration guide](MIGRATION.md) before updating an existing project.

See the [changelog](CHANGELOG.md) for the full 2.0 summary.

## Capability Protocols

Share components across screens using protocol composition:

```swift
protocol DismissibleScreen: AXScreen {
    var dismissButton: AXComponent { get }
}

extension AXScreenNavigator where Source: DismissibleScreen {
    func dismiss() async throws {
        try await Source.tap(\.dismissButton)
    }
}
```

## Documentation

- [Screen models](Sources/AXComponentKit/AXComponentKit.docc/ScreenModels.md) and [view integration](Sources/AXComponentKit/AXComponentKit.docc/IntegratingWithViews.md)
- [Writing tests](Sources/AXComponentKitTestSupport/AXComponentKitTestSupport.docc/WritingYourFirstTest.md) and [navigation](Sources/AXComponentKitTestSupport/AXComponentKitTestSupport.docc/NavigatorFundamentals.md)

## Requirements

- iOS 16+ / macOS 13+
- Swift 6.0+
- Xcode 16+

## License

See [LICENSE](LICENSE) for details.
