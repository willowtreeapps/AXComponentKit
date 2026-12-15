# Changelog

## 2.0.0

### Requirements and breaking changes

- Requires Swift 6, Xcode 16, and iOS 16 or macOS 13. The package now uses Swift 6 language mode and strict concurrency checks.
- `AXScreen` and dynamic identifier values must be `Sendable`. `AXDynamicComponent<Value>` now requires `Value: AXIdentifierConvertible`; custom values can implement `automationIdentifier` or keep `AXDynamicValue` and its `automationDynamicValue` property.
- Navigator operations use `navigate(...)` in place of `performNavigation(...)`. Tab navigation is available on `AXScreenNavigator` (`Screen.navigator.navigate(toTab:)`), not on the screen type.
- The `XCTestCase.setUp(completion:_:)` async helper was removed. Use XCTest's `setUp() async throws` override.
- `automationComponent(_:)` for a direct `AXComponent` no longer accepts an optional component or writes an `undefined` identifier for `nil`.
- `automationScrollView(_:)` no longer forces `.accessibilityElement(children: .contain)`; add that modifier yourself if your view needs it.

### Added and improved

- Optional `@AXScreen` macro with derived or custom screen identifiers, provided by the new `AXComponentKitMacroSupport` product. Shared screens can get a generated public or package `screenIdentifier` and `init()` when properties have defaults and there is no custom initializer.
- Optional dynamic values, custom prefixes, and first-match dynamic element queries and taps.
- `automationOptimized()` and `XCUIApplication.automationLaunch()` to suppress animations during AXComponentKit test runs.
- Updated scroll gestures. Screen markers remain hidden from VoiceOver.
- Failed lookups and navigation throw errors with the caller’s file and line. XCTest reports uncaught errors once. Catching an error allows recovery without a separate test failure.

See [MIGRATION.md](MIGRATION.md) for update examples.
