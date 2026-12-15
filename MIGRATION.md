# Migrating to 2.0.0

1. Use a Swift 6 toolchain (Xcode 16 or later) with an iOS 16 or macOS 13 minimum deployment target. Your app can keep its current Swift language mode. Update the package requirement to `from: "2.0.0"`. Add `AXComponentKit` to the app and `AXComponentKitTestSupport` to the UI test target. If you use `@AXScreen`, add `AXComponentKitMacroSupport` to each target that compiles those models.

2. Keep manual `AXScreen` conformances or adopt the macro. Screen models now conform to `Sendable`, so make their stored properties sendable. The macro only applies to structs and derives `LoginScreen` as `login-screen`:

   ```swift
   import AXComponentKitMacroSupport

   @AXScreen
   struct LoginScreen {
       let submitButton: AXComponent = "login-submit"
   }
   ```

   Use `@AXScreen(identifier: "existing-screen-id")` to preserve an existing identifier. The macro separates digit runs from letters, so `Login2FA` becomes `login-2-fa`. When sharing a model across modules, mark the struct and components `public` or `package`. The macro matches that access for a missing identifier and supplies `init()` for models with default values and no explicit initializer.

3. Replace `performNavigation(...)` with `navigate(...)`. Call tab navigation on a navigator:

   ```swift
   try await FirstTabScreen.navigator.navigate(toTab: \.second)
   ```

   In custom navigator extensions, use `try await navigate(file: file, line: line) { screen in ... }` and return `AXScreenNavigator<Destination>` as before. Keep these calls on the main actor because XCTest queries and navigators are main-actor isolated.

4. For `AXDynamicComponent<MyValue>`, make `MyValue` conform to `AXIdentifierConvertible` and `Sendable`. Existing `AXDynamicValue` conformances still work if their types are sendable. The resolved identifier remains `prefix_value`.

5. Replace the removed async setup helper with XCTest's native override and use `automationLaunch()` if you want animation suppression:

   ```swift
   @MainActor
   final class LoginTests: XCTestCase {
       override func setUp() async throws {
           XCUIApplication.automationLaunch()
       }
   }
   ```

   Add `.automationOptimized()` at a SwiftUI root view, or call `AXAutomation.suppressAnimationsIfNeeded()` on the main actor in a UIKit app. Both respond to the launch argument set by `automationLaunch()`. Plain `XCUIApplication().launch()` still exposes screen and component identifiers without suppressing animations.

6. Handle an optional static `AXComponent` before applying `.automationComponent(_:)`; that overload now takes a nonoptional component. Optional dynamic values remain supported through `.automationComponent(keyPath, value: optionalValue)`, which applies no identifier when the value is `nil`. If a scroll view relied on `.automationScrollView(...)` to set `.accessibilityElement(children: .contain)`, add that modifier explicitly.

7. Let failed lookups and navigation errors propagate from your throwing test when they should fail it. The error message includes the caller’s file and line. Catching the error or using `try?` handles it without recording a separate XCTest failure.
