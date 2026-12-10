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

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        correction = defaults.string(forKey: Keys.correction).flatMap(QRCorrection.init(rawValue:)) ?? .medium
        copyScanResult = defaults.object(forKey: Keys.copyScanResult) as? Bool ?? true
    }

    private enum Keys {
        static let correction = "correction"
        static let copyScanResult = "copyScanResult"
    }
}
