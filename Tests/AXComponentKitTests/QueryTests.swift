import AXComponentKit
import XCTest
@testable import AXComponentKitTestSupport

final class QueryTests: XCTestCase {
    func testDynamicQueriesRespectTheValueSeparator() throws {
        let card: AXDynamicComponent<Int> = "card"
        for prefix in ["", "featured"] {
            let predicate = try card.firstMatchPredicate(prefix: prefix, file: #file, line: #line)
            let name = prefix.isEmpty ? "card" : "featured-card"
            XCTAssertTrue(predicate.evaluate(with: ["identifier": name + "_1"]))
            for other in [name, name + "-detail_1", name + "holder_1"] {
                XCTAssertFalse(predicate.evaluate(with: ["identifier": other]))
            }
        }
    }

    func testEmptyPrefixDoesNotMatchAnArbitraryElement() throws {
        let component: AXDynamicComponent<String> = ""
        XCTAssertThrowsError(try component.firstMatchPredicate(prefix: "", file: #file, line: #line))
        let predicate = try component.firstMatchPredicate(prefix: "featured", file: #file, line: #line)
        XCTAssertTrue(predicate.evaluate(with: ["identifier": "featured_value"]))
    }

    func testCaughtErrorDoesNotRecordAnXCTestFailure() throws {
        XCTAssertThrowsError(try AXFailure.fail("Missing row", file: "Test.swift", line: 17)) { error in
            XCTAssertTrue(error.localizedDescription.contains("Test.swift:17"))
            XCTAssertTrue(error.localizedDescription.contains("Missing row"))
        }
    }
}
