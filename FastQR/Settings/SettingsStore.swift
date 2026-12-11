import Foundation

/// Ustawienia zapisywane w `UserDefaults`.
@MainActor @Observable
final class SettingsStore {
    private let defaults: UserDefaults

    /// Poziom korekcji błędów nowych kodów.
    var correction: QRCorrection {
        didSet { defaults.set(correction.rawValue, forKey: Keys.correction) }
    }

    /// Gdy na ekranie jest dokładnie jeden kod, jego tekst od razu trafia do schowka.
    var copyScanResult: Bool {
        didSet { defaults.set(copyScanResult, forKey: Keys.copyScanResult) }
    }

    /// Skrót „kod QR ze schowka”; `nil` — wyłączony.
    var generateShortcut: Shortcut? {
        didSet { save(generateShortcut, forKey: Keys.generateShortcut) }
    }

    /// Skrót „skanuj ekran”; `nil` — wyłączony.
    var scanShortcut: Shortcut? {
        didSet { save(scanShortcut, forKey: Keys.scanShortcut) }
    }

    /// Język interfejsu; bez zapisanego wyboru — angielski. Zmiana działa od razu (`L10n.shared`).
    var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: AppLanguage.defaultsKey)
            L10n.shared.language = language
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = AppLanguage.stored(in: defaults)
        correction = defaults.string(forKey: Keys.correction).flatMap(QRCorrection.init(rawValue:)) ?? .medium
        copyScanResult = defaults.object(forKey: Keys.copyScanResult) as? Bool ?? true
        generateShortcut = Self.load(from: defaults, key: Keys.generateShortcut, fallback: .generateDefault)
        scanShortcut = Self.load(from: defaults, key: Keys.scanShortcut, fallback: .scanDefault)
    }

    func shortcut(for action: HotKeyCenter.Action) -> Shortcut? {
        switch action {
        case .generate: generateShortcut
        case .scan: scanShortcut
        }
    }

    func setShortcut(_ shortcut: Shortcut?, for action: HotKeyCenter.Action) {
        switch action {
        case .generate: generateShortcut = shortcut
        case .scan: scanShortcut = shortcut
        }
    }

    // Skrót zapisany jako JSON; „null” znaczy, że użytkownik go wyłączył, a brak klucza — domyślny.
    private func save(_ shortcut: Shortcut?, forKey key: String) {
        if let data = try? JSONEncoder().encode(shortcut) { defaults.set(data, forKey: key) }
    }

    private static func load(from defaults: UserDefaults, key: String, fallback: Shortcut) -> Shortcut? {
        guard let data = defaults.data(forKey: key) else { return fallback }
        // Bez `try?`: zamieniłoby zapisane „null” (wyłączony skrót) w brak wartości, czyli domyślny skrót.
        do {
            return try JSONDecoder().decode(Shortcut?.self, from: data)
        } catch {
            return fallback
        }
    }

    private enum Keys {
        static let correction = "correction"
        static let copyScanResult = "copyScanResult"
        static let generateShortcut = "generateShortcut"
        static let scanShortcut = "scanShortcut"
    }
}
