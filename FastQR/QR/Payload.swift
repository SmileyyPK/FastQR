import Foundation

/// Co jest w kodzie QR (albo w tekście, z którego go robimy).
enum Payload: Equatable {
    /// Strona WWW (tylko http i https).
    case link(URL)
    /// `mailto:` — adres e-mail.
    case email(address: String, url: URL)
    /// `tel:` — numer telefonu.
    case phone(number: String, url: URL)
    /// `WIFI:S:nazwa;T:WPA;P:hasło;;` — dane sieci Wi-Fi.
    case wifi(WiFi)
    /// Cokolwiek innego.
    case text

    struct WiFi: Equatable {
        var ssid: String
        var password: String?
        /// WPA, WEP, nopass…; `nil`, gdy brak.
        var security: String?
        var hidden: Bool
    }

    /// Krótka nazwa rodzaju, np. do etykiety nad wynikiem.
    var label: String {
        switch self {
        case .link: L10n.t("payload.link")
        case .email: L10n.t("payload.email")
        case .phone: L10n.t("payload.phone")
        case .wifi: L10n.t("payload.wifi")
        case .text: L10n.t("payload.text")
        }
    }

    /// Adres, który można bezpiecznie otworzyć przyciskiem „Otwórz”. Inne schematy
    /// (np. `file:` czy adresy uruchamiające aplikacje) nigdy nie są otwierane.
    var openableURL: URL? {
        switch self {
        case .link(let url): url
        case .email(_, let url): url
        case .phone(_, let url): url
        case .wifi, .text: nil
        }
    }

    static func classify(_ raw: String) -> Payload {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = text.lowercased()

        if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
            if !text.contains(where: \.isWhitespace),
               let url = URL(string: text), let host = url.host(), !host.isEmpty {
                return .link(url)
            }
            return .text
        }
        if lower.hasPrefix("mailto:"), let url = URL(string: text) {
            let address = String(text.dropFirst("mailto:".count).prefix { $0 != "?" })
            let decoded = address.removingPercentEncoding ?? address
            if decoded.contains("@") { return .email(address: decoded, url: url) }
            return .text
        }
        if lower.hasPrefix("tel:"), let url = URL(string: text) {
            let number = String(text.dropFirst("tel:".count))
            if number.contains(where: \.isNumber) {
                return .phone(number: number.removingPercentEncoding ?? number, url: url)
            }
            return .text
        }
        if lower.hasPrefix("wifi:"), let wifi = parseWiFi(String(text.dropFirst("wifi:".count))) {
            return .wifi(wifi)
        }
        return .text
    }

    /// Pola `klucz:wartość` rozdzielone średnikami; `\` zabezpiecza znaki `\ ; , : "`.
    private static func parseWiFi(_ body: String) -> WiFi? {
        var fields: [String: String] = [:]
        var key: String?
        var current = ""
        var escaping = false

        func finishField() {
            if let key { fields[key.uppercased()] = current }
            key = nil
            current = ""
        }

        for character in body {
            if escaping {
                current.append(character)
                escaping = false
            } else if character == "\\" {
                escaping = true
            } else if character == ";" {
                finishField()
            } else if character == ":" && key == nil {
                key = current
                current = ""
            } else {
                current.append(character)
            }
        }
        finishField()

        guard let ssid = fields["S"], !ssid.isEmpty else { return nil }
        let password = fields["P"].flatMap { $0.isEmpty ? nil : $0 }
        let security = fields["T"].flatMap { $0.isEmpty ? nil : $0 }
        return WiFi(ssid: ssid, password: password, security: security,
                    hidden: fields["H"]?.lowercased() == "true")
    }
}
