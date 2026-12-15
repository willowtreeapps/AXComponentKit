import SwiftUI

private struct ScreenIdentityModifier: ViewModifier {
    let identifier: String

    func body(content: Content) -> some View {
        content.background(
            Color.clear
                .accessibilityIdentifier(identifier)
                .accessibilityHidden(true)
        )
    }
}

public extension View {
    /// Attaches `modelType.screenIdentifier` to this view so tests and
    /// `AXScreenNavigator.navigate(...)` can verify that the screen is visible.
    ///
    /// Apply this modifier to the root view of a screen. It adds a transparent
    /// background with the screen identifier and hides it from VoiceOver.
    func automationScreen<Model>(
        _ modelType: Model.Type
    ) -> some View where Model: AXScreen {
        modifier(ScreenIdentityModifier(identifier: modelType.screenIdentifier))
    }
}
