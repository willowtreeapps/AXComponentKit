import Foundation

/// A refinement of `AXIdentifierConvertible` for custom types used as
/// `AXDynamicComponent` values.
///
/// New types can conform directly to `AXIdentifierConvertible`. Existing types
/// conforming to `AXDynamicValue` remain supported as long as they are `Sendable`.
///
/// ```swift
/// enum Category: String, AXDynamicValue {
///     case electronics, books
///
///     var automationDynamicValue: String { rawValue }
/// }
/// ```
public protocol AXDynamicValue: AXIdentifierConvertible {
    /// A unique value that can be used to identify a corresponding
    /// `AXComponent` at runtime
    var automationDynamicValue: String { get }
}

public extension AXDynamicValue {
    var automationIdentifier: String { automationDynamicValue }
}
