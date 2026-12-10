from fastqr.payload import WiFi, classify


def test_links():
    p = classify("https://github.com/SmileyyPK")
    assert p.kind == "link" and p.url == "https://github.com/SmileyyPK"
    assert classify("  HTTP://example.com/a?b=1\n").label == "Link"
    assert classify("https://").kind == "text"
    assert classify("https://a.pl i tekst").kind == "text"
    assert classify("github.com").kind == "text"


def test_only_safe_schemes_can_be_opened():
    assert classify("file:///etc/passwd").openable_url is None
    assert classify("javascript:alert(1)").openable_url is None
    assert classify("ms-settings:privacy").openable_url is None
    assert classify("https://a.pl").openable_url
    assert classify("mailto:ktos@example.com").openable_url
    assert classify("tel:+48123456789").openable_url


def test_email_and_phone():
    email = classify("mailto:ktos%40example.com?subject=Hej")
    assert email.kind == "email" and email.value == "ktos@example.com"
    phone = classify("TEL:+48 123")
    assert phone.kind == "phone" and phone.value == "+48 123"
    assert classify("tel:abc").kind == "text"


def test_wifi():
    p = classify(r"WIFI:T:WPA;S:Dom\;Wi\:Fi;P:ha\\sło\;1;H:true;;")
    assert p.wifi == WiFi(ssid="Dom;Wi:Fi", password=r"ha\sło;1", security="WPA", hidden=True)
    open_net = classify("WIFI:S:Kawiarnia;T:nopass;P:;;")
    assert open_net.wifi == WiFi(ssid="Kawiarnia", password=None, security="nopass", hidden=False)
    assert classify("WIFI:T:WPA;P:abc;;").kind == "text"  # bez nazwy sieci to nie Wi-Fi
