import SwiftUI

/// QR w sekundę: tekst lub link ze schowka zamienia się w kod QR, a drugi skrót skanuje kod z ekranu.
/// Aplikacja działa tylko w pasku menu (`LSUIElement = YES`).
@main
struct QRwSekundeApp: App {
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
        AppModel.shared.start()
    }
}

/// Zawartość menu w pasku menu.
private struct MenuContent: View {
    let model: AppModel

    var body: some View {
        Text("QR w sekundę \(Theme.versionLabel)")
        Divider()
        Button("Kod QR ze schowka") { model.generateFromClipboard() }
        Button("Kod QR z wpisanego tekstu…") { model.generateFromTyping() }
        Button("Skanuj kod QR z ekranu") { model.scanScreen() }
        Divider()
        Button("Zakończ") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
