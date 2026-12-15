import AXComponentKit
import ScreenFixtures
import Testing

@Test func sharedScreensAreAccessibleAcrossModules() {
    #expect(Login2FA.screenIdentifier == "login-2-fa")
    #expect(Login2FA().code.id == "login-code")
    #expect(ListScreen.screenIdentifier == "shared-list")
    #expect(ListScreen().row.resolve(42).id == "row_42")
    _ = ExistingIdentifier()
    #expect(ExistingIdentifier.screenIdentifier == "custom")
    #expect(ManualScreen.screenIdentifier == "manual")
    #expect(ManualScreen().button.id == "submit")
}
