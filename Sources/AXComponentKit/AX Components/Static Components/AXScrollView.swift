import Foundation

/// Identifies a scrollable container in a screen model so scroll operations
/// can target it explicitly.
public struct AXScrollView: ExpressibleByStringLiteral, Sendable {
    /// The accessibility identifier for the scroll view.
    public let id: String

    /// Creates an `AXScrollView` with a static identifier.
    public init(stringLiteral value: StringLiteralType) {
        id = value
    }
}
