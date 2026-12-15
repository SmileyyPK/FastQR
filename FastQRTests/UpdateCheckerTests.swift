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

    func testReleaseCarriesGitHubChecksum() throws {
        let json = """
        {"tag_name": "v2.0.0", "html_url": "https://github.com/x", "assets": [
          {"name": "FastQR-macOS.zip", "browser_download_url": "https://dl/FastQR-macOS.zip", "digest": "sha256:abc123"}]}
        """
        let release = try UpdateChecker.release(from: Data(json.utf8), repo: "FastQR", app: "FastQR")
        XCTAssertEqual(release.sha256, "abc123")
    }

    @MainActor
    func testNoSelfUpdateInTests() {
        XCTAssertNil(SelfUpdater.target)  // testy i Xcode: przycisk otwiera pobieranie w przeglądarce
    }

    @MainActor
    func testHubManifestGetsTheNewVersion() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let old = folder.appendingPathComponent("FastQR.app")
        XCTAssertNil(SelfUpdater.hubManifest(old: old, version: "2.0.0", sha256: "ab"))
        try Data(#"{"version": "1.0.0", "entry": "FastQR.app", "sha256": ""}"#.utf8)
            .write(to: folder.appendingPathComponent("module.json"))
        let data = try XCTUnwrap(SelfUpdater.hubManifest(old: old, version: "2.0.0", sha256: "ab"))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(json["version"] as? String, "2.0.0")
        XCTAssertEqual(json["sha256"] as? String, "ab")
    }

    @MainActor
    func testScriptSwapsTheAppAfterItQuits() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? fm.removeItem(at: root) }
        let old = root.appendingPathComponent("Apps/My App's.app"), new = root.appendingPathComponent("cache/FastQR.app")
        for (app, text) in [(old, "old"), (new, "new")] {
            try fm.createDirectory(at: app, withIntermediateDirectories: true)
            try Data(text.utf8).write(to: app.appendingPathComponent("v"))
        }
        let bin = root.appendingPathComponent("bin")
        try fm.createDirectory(at: bin, withIntermediateDirectories: true)
        let fakeOpen = bin.appendingPathComponent("open")
        try "#!/bin/sh\necho \"$1\" > '\(root.path)/opened'\n".write(to: fakeOpen, atomically: true, encoding: .utf8)
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: fakeOpen.path)
        let script = root.appendingPathComponent("update.sh")
        try SelfUpdater.script(new: new, old: old, pid: 999_999).write(to: script, atomically: true, encoding: .utf8)
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = [script.path]
        process.environment = ["PATH": "\(bin.path):/usr/bin:/bin"]
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
        XCTAssertEqual(try String(contentsOf: old.appendingPathComponent("v"), encoding: .utf8), "new")
        XCTAssertFalse(fm.fileExists(atPath: new.path))
        XCTAssertFalse(fm.fileExists(atPath: script.path))
        let opened = try String(contentsOf: root.appendingPathComponent("opened"), encoding: .utf8)
        XCTAssertEqual(opened.trimmingCharacters(in: .whitespacesAndNewlines), old.path)
    }
}
