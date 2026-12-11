import Foundation
import Observation

/// Język interfejsu. Domyślnie angielski — bez zgadywania z ustawień systemu.
enum AppLanguage: String, CaseIterable, Codable {
    case en, pl

    static let `default`: AppLanguage = .en
    /// Klucz w `UserDefaults` (ten sam zapisuje `SettingsStore`).
    static let defaultsKey = "language"

    /// Nazwa języka w nim samym — do przełącznika w Ustawieniach.
    var label: String {
        switch self {
        case .en: "English"
        case .pl: "Polski"
        }
    }

    static func stored(in defaults: UserDefaults) -> AppLanguage {
        defaults.string(forKey: defaultsKey).flatMap(AppLanguage.init(rawValue:)) ?? .default
    }
}

/// Teksty interfejsu po angielsku (domyślnie) i po polsku. Te same klucze co `windows/fastqr/i18n.py`.
///
/// `L10n.shared.language` jest obserwowane, więc widoki SwiftUI, które wołają `L10n.t(...)`,
/// odświeżają się od razu po zmianie języka w Ustawieniach.
@Observable
final class L10n {
    static let shared = L10n()

    var language: AppLanguage

    init(language: AppLanguage = AppLanguage.stored(in: .standard)) {
        self.language = language
    }

    /// Tekst dla `key` w bieżącym języku. `{nazwa}` w tekście zastępuje `args["nazwa"]`.
    static func t(_ key: String, _ args: [String: CustomStringConvertible] = [:]) -> String {
        shared.text(key, args)
    }

    func text(_ key: String, _ args: [String: CustomStringConvertible] = [:]) -> String {
        var result = Self.strings[language]?[key] ?? Self.strings[.default]?[key] ?? key
        for (name, value) in args {
            result = result.replacingOccurrences(of: "{\(name)}", with: value.description)
        }
        return result
    }

    /// Liczba mnoga: po polsku trzy formy (1 / 2–4 / 5+), po angielsku dwie.
    static func plural(_ n: Int, one: String, few: String, many: String) -> String {
        if n == 1 { return t(one, ["n": n]) }
        if shared.language == .pl && (2...4).contains(n % 10) && !(12...14).contains(n % 100) {
            return t(few, ["n": n])
        }
        return t(many, ["n": n])
    }

    static let strings: [AppLanguage: [String: String]] = [.en: en, .pl: pl]

    private static let en: [String: String] = [
        // pasek menu
        "menu.fromTyping": "QR Code from Typed Text…",
        "menu.settings": "Settings…",
        "menu.checkUpdates": "Check for Updates…",
        "menu.downloadUpdate": "Download New Version {version}…",
        "menu.quit": "Quit",
        "action.generate": "QR Code from Clipboard",
        "action.scan": "Scan QR Code on Screen",
        // panel z kodem
        "generator.header": "QR code",
        "generator.noClipboardText": "There is no text on the clipboard. Type it below.",
        "generator.fieldLabel": "Text or link",
        "generator.placeholder": "Type text or a link…",
        "generator.tooLong": "Text too long: {size} of {limit} bytes. Shorten it or pick a lower error correction in Settings.",
        "generator.empty": "Type text or a link and the code appears right away.",
        "generator.status": "{kind} · {count} · correction {level}",
        "generator.charsOne": "1 character",
        "generator.charsFew": "{n} characters",
        "generator.charsMany": "{n} characters",
        "generator.copyImage": "Copy Image",
        "generator.savePNG": "Save PNG…",
        "generator.dragHelp": "Drag the code to another app or to Finder",
        "generator.codeAccessibility": "QR code",
        "save.title": "Save QR Code",
        "save.fileName": "qr-code.png",
        "common.copied": "Copied ✓",
        "common.done": "Done",
        "common.close": "Close",
        "common.closeEsc": "Close (Esc)",
        "common.settings": "Settings",
        "common.relaunch": "Relaunch",
        "common.openSettings": "Open Settings",
        // skanowanie
        "scan.header": "Screen scan",
        "scan.foundOne": "QR code found",
        "scan.foundFew": "{n} QR codes found",
        "scan.foundMany": "{n} QR codes found",
        "scan.notFoundTitle": "No QR code on the screen.",
        "scan.notFoundText": "Make sure the whole code is visible and not covered. If it is very small, zoom in (⌘+) and try again.",
        "scan.again": "Scan Again",
        "scan.copiedToClipboard": "Copied to clipboard ✓",
        "scan.writeEmail": "Write E-mail",
        "scan.call": "Call",
        "scan.openLink": "Open Link",
        "scan.copyPassword": "Copy Password",
        "scan.copyAll": "Copy All",
        "scan.copy": "Copy",
        "scan.wifiNetwork": "Network",
        "scan.wifiPassword": "Password",
        "scan.wifiNoPassword": "none (open network)",
        "scan.wifiSecurity": "Security",
        "scan.wifiHidden": "Hidden",
        "scan.wifiYes": "yes",
        "scan.failedTitle": "Could not take a screenshot.",
        "scan.failedText": "{error}\n\nIf screen recording permission was turned on just now, relaunch the app.",
        "scan.permissionTitle": "Screen recording permission needed",
        "scan.permissionText": """
        To find a code, the app takes a screenshot in memory only. Nothing is saved or sent.

        Turn on “FastQR” in System Settings → Privacy & Security → Screen & System Audio Recording, then relaunch the app.
        """,
        // rodzaje treści
        "payload.link": "Link",
        "payload.email": "E-mail",
        "payload.phone": "Phone",
        "payload.wifi": "Wi-Fi",
        "payload.text": "Text",
        // powitanie
        "welcome.header": "Welcome",
        "welcome.title": "FastQR runs in the menu bar",
        "welcome.text": """
        {generate} turns text or a link on the clipboard into a QR code.
        {scan} looks for a QR code on the screen and reads it.

        The QR code icon in the menu bar has the same actions and Settings, where you can change the shortcuts.
        """,
        // aktualizacje
        "update.header": "Update",
        "update.newTitle": "New version {version}",
        "update.newText": "Download it and replace FastQR in the Applications folder. Your settings and shortcuts stay.",
        "update.download": "Download",
        "update.later": "Later",
        "update.latestTitle": "You have the latest version",
        "update.latestText": "FastQR {version} is up to date.",
        "update.failedTitle": "Could not check",
        "update.errOffline": "No connection to GitHub. Check your internet.",
        "update.errNoRelease": "There are no releases on GitHub yet.",
        "update.errRateLimited": "GitHub is limiting requests for now. Try again later.",
        "update.errHTTP": "GitHub responded with error {code}.",
        "update.errInvalid": "GitHub returned a release without a version number.",
        // skróty
        "key.space": "Space",
        "shortcut.taken": "{shortcut} is already used by another app. Pick another shortcut.",
        "shortcut.failed": "Could not set {shortcut} (error {code}).",
        "shortcut.conflict": "{shortcut} is already set for “{action}”.",
        "shortcut.needsModifiers": "Use at least two modifier keys, e.g. ⌃⌥ or ⇧⌘. F1–F20 keys can be used alone.",
        "shortcut.press": "Press a shortcut…",
        "shortcut.none": "none",
        "shortcut.helpRecording": "Press a new shortcut, or Esc to cancel",
        "shortcut.helpIdle": "Click and press a new shortcut",
        "shortcut.accessibility": "Shortcut: {action}",
        "shortcut.disable": "Turn off this shortcut",
        "shortcut.disableAccessibility": "Turn off shortcut: {action}",
        // Ustawienia
        "settings.windowTitle": "Settings",
        "settings.title": "Settings",
        "settings.subtitle": "Shortcuts, code look and screen scanning.",
        "settings.shortcuts": "Shortcuts",
        "settings.shortcutsNote": "Shortcuts work in every app. Click a field and press a new combination.",
        "settings.defaults": "Defaults",
        "settings.creating": "Creating codes",
        "settings.correction": "Error correction",
        "settings.correctionNote": "Higher correction lets the code be read even when it is partly covered or dirty, but it holds less text. M is almost always enough.",
        "settings.scanning": "Screen scanning",
        "settings.copyResult": "Copy the read text to the clipboard",
        "settings.permission": "Screen recording permission",
        "settings.permissionOn": "On ✓",
        "settings.scanningNote": "The screenshot exists only in memory, just while looking for the code. Nothing is saved or sent. When there are several codes on the screen, you copy the one you want with its button.",
        "settings.system": "System",
        "settings.launchAtLogin": "Launch at login",
        "settings.loginFailed": "Could not change launch at login: {error}",
        "settings.language": "Language",
        "settings.savedInstantly": "Changes are saved instantly",
        "settings.closeHint": "⌘W close",
        "toggle.on": "on",
        "toggle.off": "off",
    ]

    private static let pl: [String: String] = [
        "menu.fromTyping": "Kod QR z wpisanego tekstu…",
        "menu.settings": "Ustawienia…",
        "menu.checkUpdates": "Sprawdź aktualizacje…",
        "menu.downloadUpdate": "Pobierz nową wersję {version}…",
        "menu.quit": "Zakończ",
        "action.generate": "Kod QR ze schowka",
        "action.scan": "Skanuj kod QR z ekranu",
        "generator.header": "Kod QR",
        "generator.noClipboardText": "W schowku nie ma tekstu. Wpisz go poniżej.",
        "generator.fieldLabel": "Tekst lub link",
        "generator.placeholder": "Wpisz tekst lub link…",
        "generator.tooLong": "Za długi tekst: {size} z {limit} bajtów. Skróć go albo wybierz niższą korekcję w Ustawieniach.",
        "generator.empty": "Wpisz tekst albo link, a kod pojawi się od razu.",
        "generator.status": "{kind} · {count} · korekcja {level}",
        "generator.charsOne": "1 znak",
        "generator.charsFew": "{n} znaki",
        "generator.charsMany": "{n} znaków",
        "generator.copyImage": "Kopiuj obraz",
        "generator.savePNG": "Zapisz PNG…",
        "generator.dragHelp": "Przeciągnij kod do innej aplikacji albo do Findera",
        "generator.codeAccessibility": "Kod QR",
        "save.title": "Zapisz kod QR",
        "save.fileName": "kod-qr.png",
        "common.copied": "Skopiowano ✓",
        "common.done": "Gotowe",
        "common.close": "Zamknij",
        "common.closeEsc": "Zamknij (Esc)",
        "common.settings": "Ustawienia",
        "common.relaunch": "Uruchom ponownie",
        "common.openSettings": "Otwórz Ustawienia",
        "scan.header": "Skanowanie ekranu",
        "scan.foundOne": "Znaleziono kod QR",
        "scan.foundFew": "Znaleziono {n} kody QR",
        "scan.foundMany": "Znaleziono {n} kodów QR",
        "scan.notFoundTitle": "Nie widzę kodu QR na ekranie.",
        "scan.notFoundText": "Sprawdź, czy kod jest cały widoczny i niczym nie zasłonięty. Jeśli jest bardzo mały, powiększ go (⌘+) i spróbuj jeszcze raz.",
        "scan.again": "Skanuj ponownie",
        "scan.copiedToClipboard": "Skopiowano do schowka ✓",
        "scan.writeEmail": "Napisz e-mail",
        "scan.call": "Zadzwoń",
        "scan.openLink": "Otwórz link",
        "scan.copyPassword": "Kopiuj hasło",
        "scan.copyAll": "Kopiuj całość",
        "scan.copy": "Kopiuj",
        "scan.wifiNetwork": "Sieć",
        "scan.wifiPassword": "Hasło",
        "scan.wifiNoPassword": "brak (sieć otwarta)",
        "scan.wifiSecurity": "Zabezpieczenia",
        "scan.wifiHidden": "Ukryta",
        "scan.wifiYes": "tak",
        "scan.failedTitle": "Nie udało się zrobić zrzutu ekranu.",
        "scan.failedText": "{error}\n\nJeśli zgoda na nagrywanie ekranu została włączona przed chwilą, uruchom aplikację ponownie.",
        "scan.permissionTitle": "Potrzebna zgoda na nagrywanie ekranu",
        "scan.permissionText": """
        Żeby znaleźć kod, aplikacja robi zrzut ekranu tylko w pamięci. Nic nie jest zapisywane ani wysyłane.

        Włącz „FastQR” w Ustawieniach systemowych → Prywatność i ochrona → Nagrywanie ekranu i dźwięku z systemu, a potem uruchom aplikację ponownie.
        """,
        "payload.link": "Link",
        "payload.email": "E-mail",
        "payload.phone": "Telefon",
        "payload.wifi": "Wi-Fi",
        "payload.text": "Tekst",
        "welcome.header": "Witaj",
        "welcome.title": "FastQR działa w pasku menu",
        "welcome.text": """
        {generate} zamienia tekst lub link ze schowka w kod QR.
        {scan} szuka kodu QR na ekranie i odczytuje go.

        Ikona kodu QR w pasku menu ma te same akcje i Ustawienia, w których zmienisz skróty.
        """,
        "update.header": "Aktualizacja",
        "update.newTitle": "Nowa wersja {version}",
        "update.newText": "Pobierz ją i zastąp FastQR w folderze Aplikacje. Ustawienia i skróty zostaną.",
        "update.download": "Pobierz",
        "update.later": "Później",
        "update.latestTitle": "Masz najnowszą wersję",
        "update.latestText": "FastQR {version} jest aktualny.",
        "update.failedTitle": "Nie udało się sprawdzić",
        "update.errOffline": "Brak połączenia z GitHubem. Sprawdź internet.",
        "update.errNoRelease": "Na GitHubie nie ma jeszcze żadnego wydania.",
        "update.errRateLimited": "GitHub chwilowo ograniczył liczbę zapytań. Spróbuj później.",
        "update.errHTTP": "GitHub odpowiedział błędem {code}.",
        "update.errInvalid": "GitHub zwrócił wydanie bez numeru wersji.",
        "key.space": "Spacja",
        "shortcut.taken": "{shortcut} jest już zajęty przez inną aplikację. Wybierz inny skrót.",
        "shortcut.failed": "Nie udało się ustawić {shortcut} (błąd {code}).",
        "shortcut.conflict": "{shortcut} jest już ustawiony dla „{action}”.",
        "shortcut.needsModifiers": "Użyj co najmniej dwóch klawiszy specjalnych, np. ⌃⌥ albo ⇧⌘. Klawisze F1–F20 mogą być same.",
        "shortcut.press": "Naciśnij skrót…",
        "shortcut.none": "brak",
        "shortcut.helpRecording": "Naciśnij nowy skrót albo Esc, żeby przerwać",
        "shortcut.helpIdle": "Kliknij i naciśnij nowy skrót",
        "shortcut.accessibility": "Skrót: {action}",
        "shortcut.disable": "Wyłącz ten skrót",
        "shortcut.disableAccessibility": "Wyłącz skrót: {action}",
        "settings.windowTitle": "Ustawienia",
        "settings.title": "Ustawienia",
        "settings.subtitle": "Skróty, wygląd kodów i skanowanie ekranu.",
        "settings.shortcuts": "Skróty",
        "settings.shortcutsNote": "Skróty działają w każdej aplikacji. Kliknij pole i naciśnij nową kombinację.",
        "settings.defaults": "Domyślne",
        "settings.creating": "Tworzenie kodu",
        "settings.correction": "Korekcja błędów",
        "settings.correctionNote": "Wyższa korekcja pozwala odczytać kod nawet wtedy, gdy jest częściowo zasłonięty lub zabrudzony, ale mieści mniej tekstu. M wystarcza prawie zawsze.",
        "settings.scanning": "Skanowanie ekranu",
        "settings.copyResult": "Kopiuj odczytany tekst do schowka",
        "settings.permission": "Zgoda na nagrywanie ekranu",
        "settings.permissionOn": "Włączona ✓",
        "settings.scanningNote": "Zrzut ekranu powstaje tylko w pamięci, na chwilę szukania kodu. Nic nie jest zapisywane ani wysyłane. Gdy na ekranie jest kilka kodów, kopiujesz wybrany przyciskiem.",
        "settings.system": "System",
        "settings.launchAtLogin": "Uruchamiaj przy logowaniu",
        "settings.loginFailed": "Nie udało się zmienić autostartu: {error}",
        "settings.language": "Język",
        "settings.savedInstantly": "Zmiany zapisują się od razu",
        "settings.closeHint": "⌘W zamknij",
        "toggle.on": "włączone",
        "toggle.off": "wyłączone",
    ]
}
