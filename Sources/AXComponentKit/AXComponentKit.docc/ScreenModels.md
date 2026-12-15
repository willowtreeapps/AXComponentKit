# Setting Up Screen Models

How to add screen models to your project

## Overview

A screen model holds the components for a single screen of content, such as a tab or one level of a navigation stack. Most examples in this guide come from the `AXComponentKitSample` app in this repository.

## Creating a Model

Each screen model conforms to ``AXScreen``. Add protocols in your test target to share capabilities such as tab navigation across screens.

### Using the `@AXScreen` Macro

Add `AXComponentKitMacroSupport` to each target that compiles the model. `@AXScreen` adds ``AXScreen`` conformance and derives `screenIdentifier` from the struct name. It separates digit runs from letters, so `Login2FA` becomes `login-2-fa` and `Screen23` becomes `screen-23`.

```swift
import AXComponentKitMacroSupport

@AXScreen
struct FirstTabScreen {
    // screenIdentifier = "first-tab-screen" (auto-generated)
}
```

You can also supply a custom identifier if the auto-derived one doesn't suit your needs:

```swift
@AXScreen(identifier: "my-custom-screen-id")
struct FirstTabScreen {}
```

To share models across modules, declare the struct and its components `public`, or use `package` for modules in one package. The macro gives the generated identifier the same access level. For these shared models, the macro also generates an accessible `init()` when all stored properties have defaults and the struct declares no initializer. If you write your own identifier or initializer, make it as accessible as the struct.

### Manual Conformance

You can conform to ``AXScreen`` directly. Provide a static `screenIdentifier` and a parameterless initializer. For internal structs whose stored properties have defaults, Swift can supply the initializer.

### Screen Identifiers

A screen identifier lets a test check which screen is visible, even when multiple screens share the same elements.

Give every screen model a unique, static `screenIdentifier`. Screen identifiers do not support dynamic values the way ``AXDynamicComponent`` does.

Here is a manual declaration for the first tab.

```swift
struct FirstTabScreen: AXScreen {
    static let screenIdentifier = "first-tab-screen"
}
```

> Note: AXComponentKit does not enforce uniqueness. Choose a naming scheme that avoids collisions.

## Defining Components

Add component properties to a screen model for the elements your tests interact with.

### Static Components

Use ``AXComponent`` for elements with a fixed identifier that does not change or get reused during the screen's lifecycle, such as a submit button or timer label.

The first tab has a button that opens a detail screen.

```swift
struct FirstTabScreen: AXScreen {
    static let screenIdentifier = "first-tab-screen"

    let detailButton: AXComponent = "first-tab-screen-detail-button"
}
```

``AXComponent``, ``AXDynamicComponent``, and ``AXScrollView`` conform to `ExpressibleByStringLiteral`, so you can declare them with string literals.

### Dynamic Components

Use ``AXDynamicComponent`` when identifiers depend on runtime data such as list rows or model IDs.

The string literal at declaration time is the identifier prefix. At runtime, AXComponentKit converts the dynamic value to a string and joins the nonempty parts with `_`.

```swift
struct SecondTabScreen: AXScreen {
    static let screenIdentifier = "second-tab-screen"

    let rowItem: AXDynamicComponent<Int> = "second-tab-dynamic-row"
}
```

`AXDynamicComponent<Value>` is generic over any ``AXIdentifierConvertible`` type.

In this example, `Value` is `Int` so each row gets a unique identifier from its item number (`1 ... 1000` in the sample app). The first three rows have these identifiers.

```
second-tab-dynamic-row_1
second-tab-dynamic-row_2
second-tab-dynamic-row_3
```

#### Default Types

`String`, `Substring`, `Int`, `UInt`, and the signed and unsigned 8-, 16-, 32-, and 64-bit integer types conform to ``AXIdentifierConvertible`` by default.

#### Custom Types

To use a custom type as `Value`, conform it to ``AXIdentifierConvertible`` (which requires `Sendable`) and implement `automationIdentifier`. Existing 1.x types conforming to ``AXDynamicValue`` continue to work once they are `Sendable`.

```swift
enum Animal: String, AXIdentifierConvertible {
    case lion
    case tiger
    case bear

    var automationIdentifier: String { rawValue }
}

struct ZooScreen: AXScreen {
    static let screenIdentifier = "zoo-screen"

    let animalRow: AXDynamicComponent<Animal> = "zoo-animal-row"
}
```

Each case produces a distinct identifier for `animalRow`.

```
zoo-animal-row_lion
zoo-animal-row_tiger
zoo-animal-row_bear
```

### Scroll Views

Scroll views are a special case to enhance test reliability. When interacting with scrolling content, test runners often have to make assumptions about which scroll view they are interacting with, and where it exists on screen. Furthermore, querying for different kinds of scroll views in a generic way can be cumbersome because `XCUIElementQuery` does not consider table and collection views to be "scroll views."

To address this, `AXComponentKit` prefers explicit declaration of scroll views to ensure the intended view is being scrolled while running tests. An example of this can be seen on the second tab screen:
```swift
struct SecondTabScreen: AXScreen {
    static let screenIdentifier = "second-tab-screen"

    let table: AXScrollView = "second-table-table-view"
}
```

`AXScrollView` designates a container for scrolling. Test code can also query it with `try await SecondTabScreen.element(\.table)`.

### Shared Components

A shared base class can expose identifiers on screens that never display those elements. Share elements through protocol composition by defining a capability protocol.

```swift
// Declare a protocol for the new capability
protocol BottomToolbarNavigable { }

// Add default components in a protocol extension
extension BottomToolbarNavigable {

    // Protocol extensions must not store any state, so
    // anything added must be a computed property
    var toolbarButtonLeading: AXComponent { 
        "bottom-toolbar-button-leading" 
    }
}

// Add this capability to one or more screens
extension FirstScreen: BottomToolbarNavigable { }
extension SecondScreen: BottomToolbarNavigable { }
extension ThirdScreen: BottomToolbarNavigable { }
```

If you find yourself with many screens that share the same capabilities, consider making a single protocol that unifies them:

```swift
// Define a protocol that encompasses an overall flow
protocol ToolbarFlowScreen: AXScreen, BottomToolbarNavigable { }

// Adopt that protocol in your screens instead of AXScreen
struct FirstScreen: ToolbarFlowScreen { 
    ...
}

struct SecondScreen: ToolbarFlowScreen { 
    ...
}

struct ThirdScreen: ToolbarFlowScreen { 
    ...
}
```

### System Components

Some system views offer limited control over accessibility identifiers. Model system UI as capability protocols, building on AXComponentKit primitives when available. For tab bars, `AXComponentKitTestSupport` provides `AXTabBarNavigable` and `AXTabComponent`, which the sample app's test target uses to define `RootTabBarNavigable`.

```swift
protocol RootTabBarNavigable: AXTabBarNavigable {}

extension RootTabBarNavigable {
    var first: AXTabComponent<FirstTabScreen> {
        .init(name: "First")
    }

    var second: AXTabComponent<SecondTabScreen> {
        .init(name: "Second")
    }
}
```

Each `AXTabComponent` pairs the tab label with its destination screen. This keeps system capabilities small and reusable across screens.
