import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// Wspólny stan aplikacji: ustawienia i panele. Tu zaczynają się obie akcje (z menu i ze skrótów).
@MainActor
final class AppModel {
    static let shared = AppModel()

    let settings = SettingsStore()
    let panels = PanelController()

    func start() {}

    // MARK: - Kod QR ze schowka

    /// Tekst lub link ze schowka zamienia się w kod QR.
    func generateFromClipboard() {
        if let text = Clipboard.text() {
            showGenerator(text: text, note: nil)
        } else {
            showGenerator(text: "", note: "W schowku nie ma tekstu. Wpisz go poniżej.")
        }
    }

    /// Pusty panel do wpisania tekstu.
    func generateFromTyping() {
        showGenerator(text: "", note: nil)
    }

    private func showGenerator(text: String, note: String?) {
        let state = GeneratorState(text: text, correction: settings.correction, note: note)
        panels.show(GeneratorView(state: state,
                                  save: { [weak self] png in self?.savePNG(png) },
                                  close: { [weak self] in self?.panels.close() }))
    }

    /// Okno „Zapisz” wymaga aktywnej aplikacji; panel w tym czasie zostaje na ekranie.
    private func savePNG(_ png: Data) {
        panels.hold { done in
            NSApp.activate()
            let savePanel = NSSavePanel()
            savePanel.title = "Zapisz kod QR"
            savePanel.nameFieldStringValue = "kod-qr.png"
            savePanel.allowedContentTypes = [.png]
            savePanel.canCreateDirectories = true
            savePanel.level = .modalPanel
            savePanel.begin { response in
                if response == .OK, let url = savePanel.url {
                    do {
                        try png.write(to: url, options: .atomic)
                    } catch {
                        let alert = NSAlert(error: error)
                        alert.runModal()
                    }
                }
                done()
            }
        }
    }
}
