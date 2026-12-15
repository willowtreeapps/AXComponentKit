import SwiftUI

public extension View {
    /// Assigns an accessibility identifier according to what is defined
    /// in the `AXScrollView` identified by the given key path.
    ///
    /// Applies the scroll view's accessibility identifier without explicitly
    /// grouping child elements. Add `.accessibilityElement(children: .contain)`
    /// yourself if your view requires it.
    ///
    /// - Parameters:
    ///   - path:
    ///         `KeyPath` relative to some `AXScreen` that identifies an `AXScrollView`.
    /// - Returns:
    ///         The view after applying the `accessibilityIdentifier` modifier.
    func automationScrollView<Model>(
        _ path: KeyPath<Model, AXScrollView>
    ) -> some View where Model: AXScreen {
        accessibilityIdentifier(Model()[keyPath: path].id)
    }
}
