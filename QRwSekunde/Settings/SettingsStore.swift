import Foundation

/// Ustawienia zapisywane w `UserDefaults`.
@MainActor @Observable
final class SettingsStore {
    private let defaults: UserDefaults

    /// Poziom korekcji błędów nowych kodów.
    var correction: QRCorrection {
        didSet { defaults.set(correction.rawValue, forKey: Keys.correction) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        correction = defaults.string(forKey: Keys.correction).flatMap(QRCorrection.init(rawValue:)) ?? .medium
    }

    private enum Keys {
        static let correction = "correction"
    }
}
