import Carbon.HIToolbox
import XCTest
@testable import FastQR

final class ShortcutTests: XCTestCase {
    func testDefaults() {
        XCTAssertEqual(Shortcut.generateDefault.displayString, "⌃⌥Q")
        XCTAssertEqual(Shortcut.scanDefault.displayString, "⌃⌥S")
        XCTAssertNotEqual(Shortcut.generateDefault, Shortcut.scanDefault)
    }

    func testRecordingNeedsTwoModifiersWithControlOptionOrCommand() {
        let q = UInt16(kVK_ANSI_Q)
        XCTAssertEqual(Shortcut.from(keyCode: q, flags: [], characters: "q"), .failure(.needsModifiers))
        XCTAssertEqual(Shortcut.from(keyCode: q, flags: [.option], characters: "q"), .failure(.needsModifiers),
                       "⌥ + litera to polski znak")
        XCTAssertEqual(Shortcut.from(keyCode: q, flags: [.command], characters: "q"), .failure(.needsModifiers))
        XCTAssertEqual(Shortcut.from(keyCode: q, flags: [.shift], characters: "Q"), .failure(.needsModifiers))
        XCTAssertEqual(Shortcut.from(keyCode: UInt16(kVK_Shift), flags: [.shift, .command], characters: ""),
                       .failure(.onlyModifier))

        let recorded = try? Shortcut.from(keyCode: q, flags: [.control, .option], characters: "q").get()
        XCTAssertEqual(recorded, .generateDefault)
    }

    func testFunctionKeyAloneIsFine() throws {
        let f5 = try Shortcut.from(keyCode: UInt16(kVK_F5), flags: [], characters: nil).get()
        XCTAssertEqual(f5.displayString, "F5")
        XCTAssertNil(f5.menuShortcut)
    }

    func testDigitsKeepTheirNameWithShift() throws {
        let one = try Shortcut.from(keyCode: UInt16(kVK_ANSI_1), flags: [.shift, .command], characters: "!").get()
        XCTAssertEqual(one.displayString, "⇧⌘1")
    }

    func testModifierOrderLikeMacMenus() throws {
        let all = try Shortcut.from(keyCode: UInt16(kVK_Space), flags: [.command, .shift, .option, .control],
                                    characters: " ").get()
        L10n.shared.language = .en
        defer { L10n.shared.language = .en }
        XCTAssertEqual(all.displayString, "⌃⌥⇧⌘Space")
        L10n.shared.language = .pl
        XCTAssertEqual(all.displayString, "⌃⌥⇧⌘Spacja")
        XCTAssertEqual(all.key, Shortcut.spaceKey, "zapisana nazwa klawisza nie zależy od języka")
        XCTAssertEqual(all.menuShortcut?.key, .space)
    }

    @MainActor
    func testSettingsKeepDisabledShortcutAndDefaults() throws {
        let suite = "FastQRTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = SettingsStore(defaults: defaults)
        XCTAssertEqual(first.generateShortcut, .generateDefault)
        XCTAssertEqual(first.scanShortcut, .scanDefault)
        XCTAssertEqual(first.correction, .medium)
        XCTAssertTrue(first.copyScanResult)

        first.generateShortcut = nil
        let f6 = Shortcut(keyCode: UInt32(kVK_F6), modifiers: 0, key: "F6")
        first.scanShortcut = f6
        first.correction = .high
        first.copyScanResult = false

        let second = SettingsStore(defaults: defaults)
        XCTAssertNil(second.generateShortcut, "wyłączony skrót nie wraca do domyślnego")
        XCTAssertEqual(second.scanShortcut, f6)
        XCTAssertEqual(second.correction, .high)
        XCTAssertFalse(second.copyScanResult)
    }
}
