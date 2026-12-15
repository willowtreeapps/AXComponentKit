import Foundation

/// A type whose values can be converted to a string suitable for use
/// as part of an automation identifier.
///
/// Conform custom types to this protocol to use them as the `Value`
/// parameter of `AXDynamicComponent`. `String`, `Substring`, `Int`, `UInt`,
/// and their signed and unsigned 8-, 16-, 32-, and 64-bit variants conform by default.
public protocol AXIdentifierConvertible: Sendable {
    /// The string representation appended to a dynamic component's prefix.
    var automationIdentifier: String { get }
}

extension String: AXIdentifierConvertible {
    public var automationIdentifier: String { self }
}

extension Substring: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension Int: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension UInt: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension Int8: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension UInt8: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension Int16: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension UInt16: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension Int32: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension UInt32: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension Int64: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}

extension UInt64: AXIdentifierConvertible {
    public var automationIdentifier: String { String(self) }
}
