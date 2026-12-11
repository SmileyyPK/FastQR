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
        codes.isEmpty
            ? L10n.t("scan.header")
            : L10n.plural(codes.count, one: "scan.foundOne", few: "scan.foundFew", many: "scan.foundMany")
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
            Text(L10n.t("scan.notFoundTitle"))
                .font(Theme.sans(17, .bold))
                .foregroundStyle(Theme.text)
            Text(L10n.t("scan.notFoundText"))
                .font(Theme.sans(13))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(L10n.t("scan.again"), action: rescan)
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
                    MonoLabel(text: L10n.t("scan.copiedToClipboard"), color: Theme.muted)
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
                    Button(copiedPassword ? L10n.t("common.copied") : L10n.t("scan.copyPassword")) {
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
        case .email: L10n.t("scan.writeEmail")
        case .phone: L10n.t("scan.call")
        default: L10n.t("scan.openLink")
        }
    }

    private var copyTitle: String {
        if case .wifi = payload { return L10n.t("scan.copyAll") }
        return L10n.t("scan.copy")
    }

    private func wifiDetails(_ wifi: Payload.WiFi) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            detailRow(L10n.t("scan.wifiNetwork"), wifi.ssid)
            detailRow(L10n.t("scan.wifiPassword"), wifi.password ?? L10n.t("scan.wifiNoPassword"))
            if let security = wifi.security {
                detailRow(L10n.t("scan.wifiSecurity"), security)
            }
            if wifi.hidden {
                detailRow(L10n.t("scan.wifiHidden"), L10n.t("scan.wifiYes"))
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
