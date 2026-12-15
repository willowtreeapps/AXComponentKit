import AXComponentKit
import Foundation

/// Identifies a tab bar item by its label so tests can find it even when
/// the tab has no custom accessibility identifier.
public struct AXTabComponent<Content>: Sendable where Content: AXScreen {
    /// The name of the represented tab. Must match the label of the tab at runtime.
    public let name: String

    /// Creates a new `AXTabComponent` with the given name
    ///
    /// - Parameter name:
    ///        The name of the represented tab. Must match the label of the tab at runtime.
    public init(name: String) {
        self.name = name
    }
}
