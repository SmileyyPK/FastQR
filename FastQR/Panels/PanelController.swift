import AppKit
import SwiftUI

/// Pływające okienko jak Spotlight: pojawia się na środku ekranu z kursorem, przyjmuje klawiaturę,
/// ale nie aktywuje aplikacji, więc po zamknięciu fokus od razu wraca do poprzedniej aplikacji.
final class FloatingPanel: NSPanel {
    /// Wywoływane, gdy panel traci klawiaturę (np. klik w inne okno).
    var onResignKey: (() -> Void)?

    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 360, height: 420),
                   styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
                   backing: .buffered, defer: false)
        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        isMovableByWindowBackground = true
        animationBehavior = .utilityWindow
        appearance = NSAppearance(named: .darkAqua)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func resignKey() {
        super.resignKey()
        onResignKey?()
    }
}

/// Pokazuje jeden panel naraz (nowy zastępuje poprzedni). Esc albo klik obok zamyka panel.
@MainActor
final class PanelController {
    private var panel: FloatingPanel?
    private var keyMonitor: Any?
    /// Gdy `true`, utrata klawiatury nie zamyka panelu (np. podczas okna „Zapisz”).
    private var holdCount = 0

    var isShowing: Bool { panel?.isVisible ?? false }

    func show<Content: View>(_ content: Content) {
        close()

        let panel = FloatingPanel()
        let host = NSHostingView(rootView: content
            .environment(\.colorScheme, .dark)
            .tint(Theme.red))
        host.sizingOptions = [.intrinsicContentSize]
        panel.contentView = host
        panel.setContentSize(host.fittingSize)
        panel.onResignKey = { [weak self, weak panel] in
            // Odczekujemy chwilę: klawiatura mogła przejść do okna tej samej aplikacji (np. „Zapisz”).
            DispatchQueue.main.async {
                guard let self, let panel, self.panel === panel, self.holdCount == 0,
                      !panel.isKeyWindow else { return }
                self.close()
            }
        }
        position(panel)
        self.panel = panel
        panel.makeKeyAndOrderFront(nil)

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            // Esc zamyka panel, także gdy kursor jest w polu tekstowym.
            guard let self, event.keyCode == 53, let panel = self.panel, event.window === panel else {
                return event
            }
            self.close()
            return nil
        }
    }

    func close() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        holdCount = 0
        guard let panel else { return }
        self.panel = nil
        panel.onResignKey = nil
        panel.orderOut(nil)
        panel.close()
        // Po „Zapisz PNG…” aplikacja jest aktywna. Gdy nie ma innych okien (np. Ustawień),
        // oddajemy fokus poprzedniej aplikacji.
        if NSApp.isActive && !NSApp.windows.contains(where: { $0.isVisible && $0.styleMask.contains(.titled) }) {
            NSApp.hide(nil)
        }
    }

    /// Na czas `work` panel nie zamyka się po utracie klawiatury. `work` woła `done` po zakończeniu.
    func hold(_ work: (_ done: @escaping () -> Void) -> Void) {
        holdCount += 1
        let panel = self.panel
        work { [weak self] in
            guard let self, self.panel === panel else { return }
            self.holdCount = max(0, self.holdCount - 1)
            panel?.makeKeyAndOrderFront(nil)
        }
    }

    /// Środek ekranu, na którym jest kursor, trochę powyżej połowy wysokości.
    private func position(_ panel: NSPanel) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        guard let area = screen?.visibleFrame else { return }
        let size = panel.frame.size
        let x = area.midX - size.width / 2
        let y = area.minY + (area.height - size.height) * 0.6
        panel.setFrameOrigin(NSPoint(x: x.rounded(), y: max(area.minY, y).rounded()))
    }
}

/// Wspólna „karta” panelu: ciemne tło, obrys, zaokrąglenie.
struct PanelChrome<Content: View>: View {
    var width: CGFloat = 360
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) { content }
            .padding(18)
            .frame(width: width, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.bg))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.line2, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .preferredColorScheme(.dark)
    }
}

/// Nagłówek panelu: etykieta mono i przycisk zamykania.
struct PanelHeader: View {
    let title: String
    let close: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            AppIconTile(size: 22)
            MonoLabel(text: title, color: Theme.muted)
            Spacer()
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Theme.panel2))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help(L10n.t("common.closeEsc"))
            .accessibilityLabel(L10n.t("common.close"))
        }
    }
}
