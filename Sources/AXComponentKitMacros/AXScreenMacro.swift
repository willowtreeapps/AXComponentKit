import SwiftSyntax
import SwiftSyntaxMacros

public struct AXScreenMacro: MemberMacro, ExtensionMacro {

    // MARK: - MemberMacro

    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let structDecl = declaration.as(StructDeclSyntax.self) else {
            throw AXScreenMacroError.notAStruct
        }

        let access = structDecl.modifiers.first {
            $0.name.text == "public" || $0.name.text == "package"
        }.map { $0.name.text + " " } ?? ""
        let members = declaration.memberBlock.members
        let variables = members.compactMap { $0.decl.as(VariableDeclSyntax.self) }
        let hasExistingIdentifier = variables.contains { varDecl in
            guard varDecl.modifiers.contains(where: { $0.name.text == "static" }) else { return false }
            return varDecl.bindings.contains { binding in
                binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == "screenIdentifier"
            }
        }
        var generated: [DeclSyntax] = []
        if !hasExistingIdentifier {
            let identifier = extractIdentifier(from: node) ?? pascalCaseToKebabCase(structDecl.name.text)
            generated.append("\(raw: access)static let screenIdentifier = \(literal: identifier)")
        }

        // Swift's implicit initializer is at most internal. Only widen it for shared
        // screens whose stored properties can all be initialized without arguments.
        if !access.isEmpty,
           !members.contains(where: { $0.decl.is(InitializerDeclSyntax.self) }),
           variables.allSatisfy(canInitializeByDefault) {
            generated.append("\(raw: access)init() {}")
        }
        return generated
    }

    // MARK: - ExtensionMacro

    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        // The member expansion reports the diagnostic for non-struct declarations.
        guard declaration.is(StructDeclSyntax.self), !protocols.isEmpty else { return [] }

        let extensionDecl: DeclSyntax = "extension \(type.trimmed): AXScreen {}"
        guard let ext = extensionDecl.as(ExtensionDeclSyntax.self) else {
            return []
        }
        return [ext]
    }

    // MARK: - Helpers

    private static func canInitializeByDefault(_ variable: VariableDeclSyntax) -> Bool {
        if variable.modifiers.contains(where: { $0.name.text == "static" }) { return true }
        return variable.bindings.allSatisfy { binding in
            if binding.initializer != nil { return true }
            switch binding.accessorBlock?.accessors {
            case .getter: return true
            case .accessors(let accessors):
                return accessors.contains { $0.accessorSpecifier.text == "get" }
            default: return false
            }
        }
    }

    /// Extracts a custom identifier string from `@AXScreen(identifier: "custom-id")`, if present.
    private static func extractIdentifier(from node: AttributeSyntax) -> String? {
        guard let arguments = node.arguments?.as(LabeledExprListSyntax.self) else {
            return nil
        }
        for argument in arguments {
            if argument.label?.trimmedDescription == "identifier",
               let stringLiteral = argument.expression.as(StringLiteralExprSyntax.self),
               stringLiteral.segments.count == 1,
               let segment = stringLiteral.segments.first?.as(StringSegmentSyntax.self) {
                return segment.content.text
            }
        }
        return nil
    }

    /// Converts a PascalCase name to kebab-case.
    ///
    /// Keep runs of digits and acronyms together, as in "Login2FA" → "login-2-fa".
    static func pascalCaseToKebabCase(_ name: String) -> String {
        let characters = Array(name)
        var result = ""

        for (index, char) in characters.enumerated() {
            if index > 0 {
                let previous = characters[index - 1]
                let digitBoundary = (previous.isLetter && char.isNumber) || (previous.isNumber && char.isLetter)
                let nextIsLower = index + 1 < characters.count && characters[index + 1].isLowercase
                if digitBoundary || (char.isUppercase && (previous.isLowercase || nextIsLower)) {
                    result.append("-")
                }
            }
            result.append(char.lowercased())
        }

        return result
    }
}

enum AXScreenMacroError: Error, CustomStringConvertible {
    case notAStruct

    var description: String {
        switch self {
        case .notAStruct:
            return "@AXScreen can only be applied to a struct"
        }
    }
}
