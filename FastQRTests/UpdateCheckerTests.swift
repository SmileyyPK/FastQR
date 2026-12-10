import XCTest
@testable import FastQR

final class UpdateCheckerTests: XCTestCase {
    func testVersionComparison() {
        let cases: [(String, String, Bool)] = [
            ("v1.2.0", "1.1.0", true), ("1.10.0", "1.9.9", true), ("v2", "1.9", true),
            ("1.1.0", "1.1.0", false), ("v1.1", "1.1.0", false), ("1.0.9", "1.1.0", false),
            ("", "1.0.0", false), ("nightly", "1.0.0", false),
        ]
        for (latest, current, expected) in cases {
            XCTAssertEqual(UpdateChecker.isNewer(latest, than: current), expected, "\(latest) vs \(current)")
        }
    }

    func testAssetNamePerArchitecture() {
        XCTAssertEqual(UpdateChecker.assetName(app: "App", appleSilicon: true), "App-macOS-AppleSilicon.zip")
        XCTAssertEqual(UpdateChecker.assetName(app: "App", appleSilicon: false), "App-macOS-Intel.zip")
    }

    func testReleasePointsToFileForThisMac() throws {
        let json = """
        {"tag_name": "v9.0.0", "html_url": "https://github.com/SmileyyPK/X/releases/tag/v9.0.0",
         "assets": [{"name": "App-macOS-AppleSilicon.zip", "browser_download_url": "https://dl/arm.zip"},
                    {"name": "App-Windows.exe", "browser_download_url": "https://dl/win.exe"}]}
        """
        let release = try UpdateChecker.release(from: Data(json.utf8), repo: "X", app: "App", appleSilicon: true)
        XCTAssertEqual(release.version, "9.0.0")
        XCTAssertEqual(release.downloadURL.absoluteString, "https://dl/arm.zip")
        let intel = try UpdateChecker.release(from: Data(json.utf8), repo: "X", app: "App", appleSilicon: false)
        XCTAssertEqual(intel.downloadURL, intel.pageURL)  // brak pliku Intel: strona wydania
    }

    func testUniversalZipIsUsedWhenNoArchSpecificFile() throws {
        let json = #"{"tag_name": "v2.0.0", "assets": [{"name": "App-macOS.zip", "browser_download_url": "https://dl/uni.zip"}]}"#
        let release = try UpdateChecker.release(from: Data(json.utf8), repo: "X", app: "App", appleSilicon: true)
        XCTAssertEqual(release.downloadURL.absoluteString, "https://dl/uni.zip")
    }

    func testReleaseWithoutVersionIsRejected() {
        XCTAssertThrowsError(try UpdateChecker.release(from: Data(#"{"tag_name": "nightly"}"#.utf8), repo: "X", app: "App")) {
            XCTAssertEqual($0 as? UpdateError, .invalid)
        }
    }

    func testNoAutomaticCheckInTests() {
        XCTAssertFalse(UpdateChecker.autoCheckAllowed)
    }
}
