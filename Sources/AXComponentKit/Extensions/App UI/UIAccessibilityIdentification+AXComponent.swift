#if canImport(UIKit)
import UIKit

@MainActor
public extension UIAccessibilityIdentification {
    /// Gets or sets the accessibility identifier as an `AXComponent`.
    var automationComponent: AXComponent {
        get {
            AXComponent(stringLiteral: accessibilityIdentifier ?? "")
        }
        set {
            accessibilityIdentifier = newValue.id
        }
    }
}
#endif
