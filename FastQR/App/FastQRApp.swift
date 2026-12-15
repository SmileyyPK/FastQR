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
        let hub = HubArguments(CommandLine.arguments.dropFirst())
        if let language = hub.language {
            AppModel.shared.setLanguage(language)  // zapis jak wybór w Ustawieniach
        }
        AppModel.shared.start(openSettings: hub.settings)
    }
}

/// Argumenty, z którymi SmileyyHub uruchamia moduły: `--settings` (od razu Ustawienia)
/// i `--language en|pl` (język interfejsu, zapisywany). Nieznany język jest pomijany.
struct HubArguments {
    var settings = false
    var language: AppLanguage?

    init<S: Sequence>(_ arguments: S) where S.Element == String {
        var iterator = arguments.makeIterator()
        while let argument = iterator.next() {
            var value: String?
            if argument == "--settings" {
                settings = true
            } else if argument == "--language" {
                value = iterator.next()
            } else if argument.hasPrefix("--language=") {
                value = String(argument.dropFirst("--language=".count))
            }
            if let value, let language = AppLanguage(rawValue: value.lowercased()) {
                self.language = language
            }
        }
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
        Button(L10n.t("menu.fromTyping")) { model.generateFromTyping() }
        Button(HotKeyCenter.Action.scan.title) { model.scanScreen() }
            .keyboardShortcut(model.settings.scanShortcut?.menuShortcut)
        Divider()
        Button(L10n.t("menu.settings")) { model.showSettings() }
            .keyboardShortcut(",")
        if !model.updateStatus.isEmpty {
            Button(model.updateStatus) {}.disabled(true)
        } else if let release = model.updateRelease {
            Button(SelfUpdater.installTitle(version: release.version)) { model.downloadUpdate() }
        } else {
            Button(L10n.t("menu.checkUpdates")) { Task { await model.checkForUpdates() } }
        }
        Divider()
        Button(L10n.t("menu.quit")) { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
