import AXComponentKitMacroSupport

@AXScreen
public struct Login2FA {
    public let code: AXComponent = "login-code"
}

@AXScreen(identifier: "shared-list")
package struct ListScreen {
    package let row: AXDynamicComponent<Int> = "row"
}

@AXScreen
public struct ExistingIdentifier {
    public static var screenIdentifier: String { "custom" }
}

@AXScreen
public struct ManualScreen: AXScreen {
    public static let screenIdentifier = "manual"
    public let button: AXComponent

    public init() {
        button = "submit"
    }
}
