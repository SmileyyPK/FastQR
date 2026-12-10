import SwiftUI

/// FastQR: tekst lub link ze schowka zamienia się w kod QR, a drugi skrót skanuje kod z ekranu.
/// Aplikacja działa tylko w pasku menu (`LSUIElement = YES`).
@main
struct FastQRApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // Czcionki strony (Space Grotesk, JetBrains Mono) — przed pierwszym oknem.
        Theme.registerFonts()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuContent(model: AppModel.shared)
        } label: {
            Image(systemName: "qrcode")
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Testy jednostkowe uruchamiają aplikację jako gospodarza — bez skrótów i paneli.
        guard NSClassFromString("XCTestCase") == nil else { return }
        AppModel.shared.start()
    }
}

/// Zawartość menu w pasku menu.
private struct MenuContent: View {
    let model: AppModel

    var body: some View {
        Text("FastQR \(Theme.versionLabel)")
        Divider()
        Button(HotKeyCenter.Action.generate.title) { model.generateFromClipboard() }
            .keyboardShortcut(model.settings.generateShortcut?.menuShortcut)
        Button("Kod QR z wpisanego tekstu…") { model.generateFromTyping() }
        Button(HotKeyCenter.Action.scan.title) { model.scanScreen() }
            .keyboardShortcut(model.settings.scanShortcut?.menuShortcut)
        Divider()
        Button("Ustawienia…") { model.showSettings() }
            .keyboardShortcut(",")
        if let release = model.updateRelease {
            Button("Pobierz nową wersję \(release.version)…") { model.downloadUpdate() }
        } else {
            Button("Sprawdź aktualizacje…") { Task { await model.checkForUpdates() } }
        }
        Divider()
        Button("Zakończ") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
