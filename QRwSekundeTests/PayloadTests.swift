import XCTest
@testable import QRwSekunde

final class PayloadTests: XCTestCase {
    func testLinks() {
        XCTAssertEqual(Payload.classify("https://github.com/SmileyyPK"),
                       .link(URL(string: "https://github.com/SmileyyPK")!))
        XCTAssertEqual(Payload.classify("  HTTP://example.com/a?b=1\n").label, "Link")
        XCTAssertEqual(Payload.classify("https://"), .text)
        XCTAssertEqual(Payload.classify("https://a.pl i tekst"), .text)
        XCTAssertEqual(Payload.classify("github.com"), .text)
    }

    func testOnlySafeSchemesCanBeOpened() {
        XCTAssertNil(Payload.classify("file:///etc/passwd").openableURL)
        XCTAssertNil(Payload.classify("javascript:alert(1)").openableURL)
        XCTAssertNil(Payload.classify("x-apple.systempreferences:").openableURL)
        XCTAssertNotNil(Payload.classify("https://a.pl").openableURL)
        XCTAssertNotNil(Payload.classify("mailto:ktos@example.com").openableURL)
        XCTAssertNotNil(Payload.classify("tel:+48123456789").openableURL)
    }

    func testEmailAndPhone() {
        guard case .email(let address, _) = Payload.classify("mailto:ktos%40example.com?subject=Hej") else {
            return XCTFail("powinien być e-mail")
        }
        XCTAssertEqual(address, "ktos@example.com")

        guard case .phone(let number, _) = Payload.classify("TEL:+48 123") else {
            return XCTFail("powinien być telefon")
        }
        XCTAssertEqual(number, "+48 123")
        XCTAssertEqual(Payload.classify("tel:abc"), .text)
    }

    func testWiFi() {
        let payload = Payload.classify(#"WIFI:T:WPA;S:Dom\;Wi\:Fi;P:ha\\sło\;1;H:true;;"#)
        XCTAssertEqual(payload, .wifi(.init(ssid: "Dom;Wi:Fi", password: #"ha\sło;1"#, security: "WPA", hidden: true)))

        let open = Payload.classify("WIFI:S:Kawiarnia;T:nopass;P:;;")
        XCTAssertEqual(open, .wifi(.init(ssid: "Kawiarnia", password: nil, security: "nopass", hidden: false)))

        XCTAssertEqual(Payload.classify("WIFI:T:WPA;P:abc;;"), .text, "bez nazwy sieci to nie Wi-Fi")
    }
}
