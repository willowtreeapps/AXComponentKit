# Changelog

## 2.0.0

### Requirements and breaking changes

- Requires Swift 6.0+, Xcode 16+, and iOS 16+ or macOS 13+. The package now uses Swift 6 language mode with strict concurrency checking.
- `AXScreen` and dynamic identifier values must conform to `Sendable`. `AXDynamicComponent<Value>` now requires `Value: AXIdentifierConvertible`. Custom types can implement `automationIdentifier` or keep `AXDynamicValue` (`automationDynamicValue`).
- Navigator operations now use `navigate(...)` instead of `performNavigation(...)`. Use `AXScreenNavigator` for tab navigation (`Screen.navigator.navigate(toTab:)`). The shortcut on `AXScreen` was removed.
- Removed `XCTestCase.setUp(completion:_:)`. Override `setUp() async throws` directly.
- `View.automationComponent(_:)` now takes a non-optional `AXComponent`. It no longer writes `"undefined"` for `nil`.
- `View.automationScrollView(_:)` no longer applies `.accessibilityElement(children: .contain)`. Add it explicitly if your view needs it.

### Added and improved

- The optional `@AXScreen` macro in the new `AXComponentKitMacroSupport` product generates a derived or custom `screenIdentifier` matching a `public` or `package` struct's access level. It also generates a matching `init()` when all stored properties have defaults and no initializer is declared.
- Optional dynamic values, custom prefixes, and first-match dynamic element queries (`firstElement(anyOf:)`, `tapFirst(anyOf:)`).
- `.automationOptimized()`, `AXAutomation.suppressAnimationsIfNeeded()`, and `XCUIApplication.automationLaunch()` to suppress animations during test runs.
- Updated scroll gestures and hid screen identity backgrounds from VoiceOver.
- Failed lookups and navigation throw errors with the caller's file and line. Uncaught errors fail once in XCTest, and caught errors no longer record a separate failure.

See [MIGRATION.md](MIGRATION.md) for update examples.
