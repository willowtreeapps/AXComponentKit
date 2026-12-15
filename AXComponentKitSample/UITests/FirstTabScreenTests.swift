import AXComponentKitTestSupport
import XCTest

@MainActor
final class FirstTabScreenTests: XCTestCase {
    func testFirstPageElementsExist() async throws {
        // Screen and component identifiers must also work without animation suppression.
        XCUIApplication().launch()
        try await FirstTabScreen.exists()
        try await FirstTabScreen.element(\.detailButton)
    }

    func testCanNavigateToDetailScreen() async throws {
        XCUIApplication.automationLaunch()
        try await FirstTabScreen.navigator.navigateToDetailScreen()
    }
}
