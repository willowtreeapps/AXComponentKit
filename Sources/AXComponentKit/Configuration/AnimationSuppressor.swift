#if canImport(UIKit)
import UIKit

@MainActor
final class AnimationSuppressor {
    static let shared = AnimationSuppressor()
    private var windowObserver: NSObjectProtocol?

    func activate() {
        guard windowObserver == nil else { return }
        UIView.setAnimationsEnabled(false)
        windowObserver = NotificationCenter.default.addObserver(
            forName: UIWindow.didBecomeVisibleNotification,
            object: nil,
            queue: .main
        ) { notification in
            guard let window = notification.object as? UIWindow else { return }
            MainActor.assumeIsolated {
                window.layer.speed = 100
            }
        }
    }
}
#endif
