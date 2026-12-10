import SwiftUI

/// Panel z wynikiem skanowania: każdy znaleziony kod osobno, z przyciskami „Kopiuj” i „Otwórz”.
struct ScanResultView: View {
    let codes: [String]
    /// Czy jedyny znaleziony kod został już skopiowany do schowka.
    let autoCopied: Bool
    let open: (URL) -> Void
    let rescan: () -> Void
    let close: () -> Void

    var body: some View {
        PanelChrome(width: 400) {
            PanelHeader(title: title, close: close)

            if codes.isEmpty {
                notFound
            } else if codes.count <= 2 {
                list
            } else {
                ScrollView { list }
                    .frame(height: 440)
                    .scrollIndicators(.automatic)
            }
        }
    }

    private var title: String {
        switch codes.count {
        case 0: "Skanowanie ekranu"
        case 1: "Znaleziono kod QR"
        case 2...4: "Znaleziono \(codes.count) kody QR"
        default: "Znaleziono \(codes.count) kodów QR"
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(codes.enumerated()), id: \.offset) { _, code in
                CodeCard(code: code, initiallyCopied: autoCopied && codes.count == 1, open: open)
            }
        }
    }

    private var notFound: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Nie widzę kodu QR na ekranie.")
                .font(Theme.sans(17, .bold))
                .foregroundStyle(Theme.text)
            Text("Sprawdź, czy kod jest cały widoczny i niczym nie zasłonięty. Jeśli jest bardzo mały, powiększ go (⌘+) i spróbuj jeszcze raz.")
                .font(Theme.sans(13))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button("Skanuj ponownie", action: rescan)
                .buttonStyle(.primary)
        }
    }
}

/// Jeden znaleziony kod.
private struct CodeCard: View {
    let code: String
    let initiallyCopied: Bool
    let open: (URL) -> Void

    @State private var copiedText = false
    @State private var copiedPassword = false

    private var payload: Payload { Payload.classify(code) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                MonoLabel(text: payload.label, color: Theme.red)
                Spacer()
                if copiedText {
                    MonoLabel(text: "Skopiowano do schowka ✓", color: Theme.muted)
                }
            }

            if case .wifi(let wifi) = payload {
                wifiDetails(wifi)
            } else {
                Text(code)
                    .font(payload == .text ? Theme.sans(14) : Theme.mono(13))
                    .foregroundStyle(Theme.text)
                    .lineLimit(8)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                if let url = payload.openableURL {
                    Button(openTitle) { open(url) }
                        .buttonStyle(.primary)
                }
                if case .wifi(let wifi) = payload, let password = wifi.password {
                    Button(copiedPassword ? "Skopiowano ✓" : "Kopiuj hasło") {
                        Clipboard.copy(password)
                        flash($copiedPassword)
                        copiedText = false
                    }
                    .buttonStyle(.primary)
                }
                Button(copyTitle) {
                    Clipboard.copy(code)
                    copiedPassword = false
                    copiedText = true
                }
                .buttonStyle(.ghost)
                Spacer(minLength: 0)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.panel))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))
        .onAppear { copiedText = initiallyCopied }
    }

    private var openTitle: String {
        switch payload {
        case .email: "Napisz e-mail"
        case .phone: "Zadzwoń"
        default: "Otwórz link"
        }
    }

    private var copyTitle: String {
        if case .wifi = payload { return "Kopiuj całość" }
        return "Kopiuj"
    }

    private func wifiDetails(_ wifi: Payload.WiFi) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            detailRow("Sieć", wifi.ssid)
            detailRow("Hasło", wifi.password ?? "brak (sieć otwarta)")
            if let security = wifi.security {
                detailRow("Zabezpieczenia", security)
            }
            if wifi.hidden {
                detailRow("Ukryta", "tak")
            }
        }
    }

    private func detailRow(_ name: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(name)
                .font(Theme.sans(12.5))
                .foregroundStyle(Theme.dim)
                .frame(width: 104, alignment: .leading)
            Text(value)
                .font(Theme.mono(13))
                .foregroundStyle(Theme.text)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func flash(_ flag: Binding<Bool>) {
        flag.wrappedValue = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            flag.wrappedValue = false
        }
    }
}

/// Prosty panel z komunikatem i przyciskami (np. brak zgody na nagrywanie ekranu, błąd).
struct MessageView: View {
    struct Action {
        let title: String
        var primary = false
        let run: () -> Void
    }

    let header: String
    let title: String
    let message: String
    let actions: [Action]
    let close: () -> Void

    var body: some View {
        PanelChrome(width: 400) {
            PanelHeader(title: header, close: close)
            Text(title)
                .font(Theme.sans(17, .bold))
                .foregroundStyle(Theme.text)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(Theme.sans(13))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            if !actions.isEmpty {
                HStack(spacing: 10) {
                    ForEach(Array(actions.enumerated()), id: \.offset) { _, action in
                        if action.primary {
                            Button(action.title, action: action.run).buttonStyle(.primary)
                        } else {
                            Button(action.title, action: action.run).buttonStyle(.ghost)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }
}
