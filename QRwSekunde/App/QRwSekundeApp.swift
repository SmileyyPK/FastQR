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
            MenuContent()
        } label: {
            Image(systemName: "qrcode")
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {}
}

/// Zawartość menu w pasku menu.
private struct MenuContent: View {
    var body: some View {
        Text("QR w sekundę \(Theme.versionLabel)")
        Divider()
        Button("Zakończ") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
