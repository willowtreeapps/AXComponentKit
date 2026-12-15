import Foundation

/// Provides detection and optimization for AXComponentKit automation test runs.
public enum AXAutomation {
    package static let runnerArgument = "-AXComponentKitRunnerActive"

    /// Whether the app was launched by an AXComponentKit test runner.
    public static let isActive = ProcessInfo.processInfo.arguments.contains(runnerArgument)

    /// Disables UIKit animations and speeds up Core Animation when the
    /// AXComponentKit runner argument is present. Plain launches are unaffected.
    ///
    /// Call this from `AppDelegate.application(_:didFinishLaunchingWithOptions:)`
    /// or `App.init()` in UIKit and hybrid apps. For SwiftUI apps, prefer
    /// `.automationOptimized()`, which also disables SwiftUI transaction animations.
    @MainActor
    public static func suppressAnimationsIfNeeded() {
        guard isActive else { return }
        #if canImport(UIKit)
        AnimationSuppressor.shared.activate()
        #endif
    }

    @available(*, deprecated, renamed: "suppressAnimationsIfNeeded")
    @MainActor
    public static func optimizeIfNeeded() {
        suppressAnimationsIfNeeded()
    }
}
