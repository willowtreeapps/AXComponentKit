import Foundation

public extension AXScreen {
    // MARK: Static Component

    /// Returns the `AXComponent` at `path`.
    ///
    /// - Parameter path: Key path to the component on `Self`.
    /// - Returns: An `AXComponent` for use in `XCUIElement` queries.
    static func component(
        _ path: KeyPath<Self, AXComponent>
    ) -> AXComponent {
        Self()[keyPath: path]
    }

    // MARK: ScrollView

    /// Returns an `AXComponent` representing the `AXScrollView` at `path`.
    ///
    /// - Parameter path: Key path to the scroll view on `Self`.
    /// - Returns: An `AXComponent` with the scroll view's identifier.
    static func component(
        _ path: KeyPath<Self, AXScrollView>
    ) -> AXComponent {
        .init(stringLiteral: Self()[keyPath: path].id)
    }

    // MARK: Dynamic Component

    /// Resolves the `AXDynamicComponent` at `path` with `value`.
    ///
    /// - Parameters:
    ///   - path: Key path to the dynamic component on `Self`.
    ///   - value: The unique dynamic value, such as a row index or UUID string.
    /// - Returns: A resolved `AXComponent` for use in `XCUIElement` queries.
    static func component<Value>(
        _ path: KeyPath<Self, AXDynamicComponent<Value>>,
        value: Value
    ) -> AXComponent where Value: AXIdentifierConvertible {
        Self()[keyPath: path].resolve(value)
    }
}
