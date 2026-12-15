import Foundation

/// A screen model grouping the automation components for one screen of UI.
///
/// Each screen provides a unique `screenIdentifier` used by UI tests and
/// navigators to verify that the screen is visible.
public protocol AXScreen: Sendable {
    /// Creates an instance of the screen model for resolving component key paths.
    init()

    /// A unique accessibility identifier attached to the screen's root view.
    static var screenIdentifier: String { get }
}
