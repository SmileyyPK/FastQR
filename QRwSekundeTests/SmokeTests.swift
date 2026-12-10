import XCTest
@testable import QRwSekunde

final class SmokeTests: XCTestCase {
    func testVersionLabel() {
        XCTAssertTrue(Theme.versionLabel.hasPrefix("v"))
    }
}
