import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@testable import AXComponentKitMacros

// SwiftSyntax's XCTest wrapper reports mismatches as warnings under Swift Testing.
private func checkExpansion(
    _ source: String,
    expandedSource: String,
    diagnostics: [DiagnosticSpec] = [],
    alreadyConforms: Bool = false,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    let spec = MacroSpec(type: AXScreenMacro.self, conformances: alreadyConforms ? [] : ["AXScreen"])
    assertMacroExpansion(
        source,
        expandedSource: expandedSource,
        diagnostics: diagnostics,
        macroSpecs: ["AXScreen": spec],
        failureHandler: { Issue.record(Comment(rawValue: $0.message), sourceLocation: sourceLocation) }
    )
}

// MARK: - pascalCaseToKebabCase

@Suite("PascalCase to kebab-case conversion")
struct PascalCaseToKebabCaseTests {
    @Test("Simple PascalCase")
    func simplePascalCase() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("FirstTabScreen") == "first-tab-screen")
    }

    @Test("Leading acronym")
    func leadingAcronym() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("UIKit") == "ui-kit")
    }

    @Test("Multi-letter acronym mid-word")
    func midAcronym() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("URLSession") == "url-session")
    }

    @Test("Two-letter prefix")
    func twoLetterPrefix() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("AXScreen") == "ax-screen")
    }

    @Test("Single word")
    func singleWord() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("Login") == "login")
    }

    @Test("All uppercase")
    func allUppercase() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("HTTP") == "http")
    }

    @Test("Already lowercase")
    func alreadyLowercase() {
        #expect(AXScreenMacro.pascalCaseToKebabCase("settings") == "settings")
    }

    @Test(arguments: [
        ("Login2FA", "login-2-fa"),
        ("Screen23", "screen-23"),
        ("V2beta", "v-2-beta"),
        ("HTTP2Server", "http-2-server"),
    ])
    func digitBoundaries(name: String, expected: String) {
        #expect(AXScreenMacro.pascalCaseToKebabCase(name) == expected)
    }
}

// MARK: - Macro expansion

@Suite("@AXScreen macro expansion")
struct AXScreenMacroExpansionTests {
    @Test("Generates screenIdentifier and AXScreen conformance")
    func basicExpansion() {
        checkExpansion(
            """
            @AXScreen
            struct LoginScreen {
                let usernameField: AXComponent = "login-username"
            }
            """,
            expandedSource: """
            struct LoginScreen {
                let usernameField: AXComponent = "login-username"

                static let screenIdentifier = "login-screen"
            }

            extension LoginScreen: AXScreen {
            }
            """
        )
    }

    @Test("Uses custom identifier when provided")
    func customIdentifier() {
        checkExpansion(
            """
            @AXScreen(identifier: "my-custom-id")
            struct LoginScreen {
            }
            """,
            expandedSource: """
            struct LoginScreen {

                static let screenIdentifier = "my-custom-id"
            }

            extension LoginScreen: AXScreen {
            }
            """
        )
    }

    @Test("Falls back to derived name for interpolated identifier")
    func interpolatedIdentifierFallback() {
        checkExpansion(
            #"""
            @AXScreen(identifier: "foo\(bar)")
            struct LoginScreen {
            }
            """#,
            expandedSource: #"""
            struct LoginScreen {

                static let screenIdentifier = "login-screen"
            }

            extension LoginScreen: AXScreen {
            }
            """#
        )
    }

    @Test("Skips screenIdentifier when already declared")
    func existingScreenIdentifier() {
        checkExpansion(
            """
            @AXScreen
            struct LoginScreen {
                static let screenIdentifier = "manual-id"
            }
            """,
            expandedSource: """
            struct LoginScreen {
                static let screenIdentifier = "manual-id"
            }

            extension LoginScreen: AXScreen {
            }
            """
        )
    }

    @Test("Skips conformance when type already conforms")
    func existingConformance() {
        checkExpansion(
            """
            @AXScreen
            struct LoginScreen: AXScreen {
            }
            """,
            expandedSource: """
            struct LoginScreen: AXScreen {

                static let screenIdentifier = "login-screen"
            }
            """,
            alreadyConforms: true
        )
    }

    @Test("Does not synthesize an initializer for uninitialized storage")
    func requiredProperty() {
        checkExpansion(
            """
            @AXScreen
            public struct LoginScreen {
                public let field: AXComponent
            }
            """,
            expandedSource: """
            public struct LoginScreen {
                public let field: AXComponent

                public static let screenIdentifier = "login-screen"
            }

            extension LoginScreen: AXScreen {
            }
            """
        )
    }

    @Test("Errors when applied to a class")
    func errorOnClass() {
        checkExpansion(
            """
            @AXScreen
            class LoginScreen {
            }
            """,
            expandedSource: """
            class LoginScreen {
            }
            """,
            diagnostics: [
                DiagnosticSpec(message: "@AXScreen can only be applied to a struct", line: 1, column: 1),
            ]
        )
    }
}
