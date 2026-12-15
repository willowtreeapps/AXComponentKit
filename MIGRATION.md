# Migrating to 2.0.0

1. Build with a Swift 6 toolchain (Xcode 16+) and set your deployment target to iOS 16+ or macOS 13+. Your app can keep its current Swift language mode. Update the package requirement to `from: "2.0.0"`, link `AXComponentKit` to the app target and `AXComponentKitTestSupport` to the UI test target, and add `AXComponentKitMacroSupport` to every target that compiles `@AXScreen` models.

2. Keep manual `AXScreen` conformances or adopt `@AXScreen`. Screen models now require `Sendable`, so make stored properties `Sendable`. The macro applies only to structs and derives `login-screen` from `LoginScreen`.

   ```swift
   import AXComponentKitMacroSupport

   @AXScreen
   struct LoginScreen {
       let submitButton: AXComponent = "login-submit"
   }
   ```

   Use `@AXScreen(identifier: "existing-screen-id")` to keep an existing identifier. The macro separates digit runs from letters, so `Login2FA` becomes `login-2-fa` and `Screen23` becomes `screen-23`. For cross-module models, mark the struct and its components `public` or `package`. The macro matches that access level on a generated `screenIdentifier` and synthesizes `init()` when all stored properties have defaults and no initializer is declared.

3. Replace `performNavigation(...)` with `navigate(...)`. Call tab navigation on a navigator:

   ```swift
   try await FirstTabScreen.navigator.navigate(toTab: \.second)
   ```

   In custom navigator extensions, use `try await navigate(file: file, line: line) { screen in ... }` and return `AXScreenNavigator<Destination>` as before. Keep these calls on the main actor because XCTest queries and navigators are main-actor isolated.

4. For `AXDynamicComponent<MyValue>`, conform `MyValue` to `AXIdentifierConvertible` (which requires `Sendable`). Existing `AXDynamicValue` conformances still work once those types conform to `Sendable`. Resolved identifiers remain `prefix_value`.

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

6. Unwrap optional static `AXComponent` values before calling `.automationComponent(_:)`, which now takes a non-optional component. Optional dynamic values remain supported via `.automationComponent(keyPath, value: optionalValue)`, which omits the identifier when the value is `nil`. If a scroll view relied on `.automationScrollView(_:)` to apply `.accessibilityElement(children: .contain)`, add that modifier explicitly.

7. Let lookup and navigation errors propagate from throwing tests so XCTest reports the failure. The error message includes the caller's file and line. Catching an error or using `try?` lets you recover without recording a separate XCTest failure.
