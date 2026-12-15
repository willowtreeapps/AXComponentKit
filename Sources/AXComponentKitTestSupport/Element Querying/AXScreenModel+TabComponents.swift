import AXComponentKit
import Foundation
import XCTest

@MainActor
public extension AXScreen {
    /// Asynchronously fetches an `XCUIElement` represented by the given `KeyPath`.
    /// The returned element is guaranteed to exist when this function returns and can be
    /// safely interacted with.
    ///
    /// This is the preferred way to interact with UI elements, as not waiting for them to exist
    /// is a common source of flaky test failures due to laggy interactions in slow execution
    /// environments, such as a virtual instance in a CI pipeline.
    ///
    /// ```swift
    /// let tab = try await FirstTabScreen.element(\.second)
    /// tab.tap()
    /// ```
    ///
    /// - Parameters:
    ///   - path:
    ///         `KeyPath` relative to `Self` that identifies an `AXTabComponent`.
    ///   - timeout:
    ///         Duration of time that this call should wait for the element to come into existence.
    ///         The default is 10 seconds.
    ///   - file:
    ///         The file to present an error in if a failure occurs.
    ///         The default is the filename of the test case where you call this function.
    ///   - line:
    ///         The line number to present an error on if a failure occurs.
    ///         The default is the line number of the test case where you call this function.
    /// - Returns:
    ///         A resolved `XCUIElement` whose existence has been ensured
    @discardableResult
    static func element<Screen>(
        _ path: KeyPath<Self, AXTabComponent<Screen>>,
        timeout: Measurement<UnitDuration> = .seconds(10),
        file: StaticString = #file,
        line: UInt = #line
    ) async throws -> XCUIElement where Screen: AXScreen {
        let component = Self()[keyPath: path]
        let tabItem = assumedElement(path, file: file, line: line)
        _ = try tabItem.awaitingExistence(timeout: timeout, "\"\(component.name)\" tab not found", file: file, line: line)
        return tabItem
    }

    /// Fetches the tab bar button represented by `path` without waiting for it to exist.
    ///
    /// For most use cases, prefer `element(_:timeout:file:line:)` to wait for existence first.
    /// The `file` and `line` arguments are unused and retained for source compatibility.
    ///
    /// - Returns: The `XCUIElement` for the `AXTabComponent` at `path`, with no guarantee of existence.
    static func assumedElement<Screen>(
        _ path: KeyPath<Self, AXTabComponent<Screen>>,
        file _: StaticString = #file,
        line _: UInt = #line
    ) -> XCUIElement where Screen: AXScreen {
        let component = Self()[keyPath: path]
        let predicate = NSPredicate(format: "label ==[c] %@", component.name)
        let tabItem = XCUIApplication().tabBars.buttons.matching(predicate).firstMatch
        return tabItem
    }
}
