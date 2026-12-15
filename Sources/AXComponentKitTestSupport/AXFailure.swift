import Foundation

/// A test failure error that carries source location for call-site attribution.
///
/// XCTest reports the error if it escapes the test. Callers may catch it to
/// handle a missing element without recording a failure.
///
/// `@unchecked Sendable` is safe: all stored properties (`StaticString`, `UInt`)
/// are immutable value types, and `NSError` is itself `@unchecked Sendable`.
final class AXFailure: NSError, @unchecked Sendable {
    let sourceFile: StaticString
    let sourceLine: UInt

    init(_ message: String, file: StaticString, line: UInt) {
        self.sourceFile = file
        self.sourceLine = line
        super.init(
            domain: "com.axcomponentkit.testsupport",
            code: 1,
            userInfo: [
                NSLocalizedDescriptionKey: "\(file):\(line): \(message)",
            ]
        )
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError()
    }
}

extension AXFailure {
    static func fail(
        _ message: String,
        file: StaticString,
        line: UInt
    ) throws -> Never {
        throw AXFailure(message, file: file, line: line)
    }
}
