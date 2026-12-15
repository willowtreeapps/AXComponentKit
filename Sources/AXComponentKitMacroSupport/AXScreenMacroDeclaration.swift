import AXComponentKit

/// Synthesizes `AXScreen` conformance and derives `screenIdentifier` in
/// kebab-case from the struct name.
///
/// For `public` and `package` structs, the generated `screenIdentifier`
/// matches that access level. The macro generates a matching `init()` when
/// all stored properties have default values and no initializer is declared.
@attached(member, names: named(screenIdentifier), named(init))
@attached(extension, conformances: AXScreen)
public macro AXScreen() = #externalMacro(module: "AXComponentKitMacros", type: "AXScreenMacro")

/// Synthesizes `AXScreen` conformance using a custom string literal for
/// `screenIdentifier`.
///
/// - Parameter identifier: The screen identifier string literal to generate.
@attached(member, names: named(screenIdentifier), named(init))
@attached(extension, conformances: AXScreen)
public macro AXScreen(identifier: String) = #externalMacro(module: "AXComponentKitMacros", type: "AXScreenMacro")
