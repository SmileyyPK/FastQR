import XCTest
@testable import FastQR

final class L10nTests: XCTestCase {
    override func setUp() {
        super.setUp()
        L10n.shared.language = .en
    }

    override func tearDown() {
        L10n.shared.language = .en
        super.tearDown()
    }

    func testEnglishIsTheDefault() {
        XCTAssertEqual(AppLanguage.default, .en)
        let suite = "FastQRTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertEqual(AppLanguage.stored(in: defaults), .en, "bez zapisanego wyboru — angielski")
        defaults.set("xx", forKey: AppLanguage.defaultsKey)
        XCTAssertEqual(AppLanguage.stored(in: defaults), .en)
        XCTAssertEqual(L10n(language: .en).text("menu.quit"), "Quit")
    }

    func testEveryKeyExistsInBothLanguages() {
        let en = Set(L10n.strings[.en]!.keys)
        let pl = Set(L10n.strings[.pl]!.keys)
        XCTAssertFalse(en.isEmpty)
        XCTAssertEqual(en.subtracting(pl), [], "brak tłumaczenia na polski")
        XCTAssertEqual(pl.subtracting(en), [], "brak tłumaczenia na angielski")
        for language in AppLanguage.allCases {
            for (key, text) in L10n.strings[language]! {
                XCTAssertFalse(text.isEmpty, "\(language) \(key)")
            }
        }
    }

    func testPlaceholdersMatch() throws {
        let regex = try NSRegularExpression(pattern: "\\{([A-Za-z]+)\\}")
        func names(_ text: String) -> Set<String> {
            let range = NSRange(text.startIndex..., in: text)
            return Set(regex.matches(in: text, range: range).compactMap { Range($0.range(at: 1), in: text).map { String(text[$0]) } })
        }
        for (key, english) in L10n.strings[.en]! {
            XCTAssertEqual(names(english), names(L10n.strings[.pl]![key] ?? ""), key)
        }
    }

    func testSwitchingToPolishChangesTexts() {
        XCTAssertEqual(HotKeyCenter.Action.generate.title, "QR Code from Clipboard")
        XCTAssertEqual(Payload.classify("tel:123").label, "Phone")
        XCTAssertEqual(UpdateError.offline.errorDescription, "No connection to GitHub. Check your internet.")
        L10n.shared.language = .pl
        XCTAssertEqual(HotKeyCenter.Action.generate.title, "Kod QR ze schowka")
        XCTAssertEqual(Payload.classify("tel:123").label, "Telefon")
        XCTAssertEqual(L10n.t("update.latestText", ["version": "1.3.0"]), "FastQR 1.3.0 jest aktualny.")
    }

    func testPluralForms() {
        func chars(_ n: Int) -> String {
            L10n.plural(n, one: "generator.charsOne", few: "generator.charsFew", many: "generator.charsMany")
        }
        XCTAssertEqual([1, 2, 5].map(chars), ["1 character", "2 characters", "5 characters"])
        L10n.shared.language = .pl
        XCTAssertEqual([1, 2, 5, 12, 22, 25].map(chars),
                       ["1 znak", "2 znaki", "5 znaków", "12 znaków", "22 znaki", "25 znaków"])
    }

    @MainActor
    func testLanguageSettingPersistsAndAppliesImmediately() throws {
        let suite = "FastQRTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = SettingsStore(defaults: defaults)
        XCTAssertEqual(first.language, .en, "istniejący użytkownik bez klucza „language” dostaje angielski")
        first.language = .pl
        XCTAssertEqual(L10n.shared.language, .pl)
        XCTAssertEqual(L10n.t("menu.quit"), "Zakończ")

        let second = SettingsStore(defaults: defaults)
        XCTAssertEqual(second.language, .pl)
        second.language = .en
        XCTAssertEqual(SettingsStore(defaults: defaults).language, .en)
    }
}

/// Argumenty od SmileyyHub: `--settings` i `--language en|pl`.
final class HubArgumentsTests: XCTestCase {
    func testNothing() {
        let hub = HubArguments([String]())
        XCTAssertFalse(hub.settings)
        XCTAssertNil(hub.language)
    }

    func testSettingsAndLanguage() {
        let hub = HubArguments(["--language", "pl", "--settings"])
        XCTAssertTrue(hub.settings)
        XCTAssertEqual(hub.language, .pl)
        XCTAssertEqual(HubArguments(["--language=EN"]).language, .en)
    }

    func testUnknownOrMissingLanguageIsIgnored() {
        XCTAssertNil(HubArguments(["--language", "de"]).language)
        XCTAssertNil(HubArguments(["--language"]).language)
        XCTAssertTrue(HubArguments(["-psn_0_1", "--settings"]).settings)
    }
}
