"""Co jest w kodzie QR (albo w tekście, z którego go robimy). Odpowiednik Payload.swift."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Optional
from urllib.parse import unquote, urlsplit


@dataclass(frozen=True)
class WiFi:
    ssid: str
    password: Optional[str] = None
    security: Optional[str] = None  # WPA, WEP, nopass…
    hidden: bool = False


@dataclass(frozen=True)
class Payload:
    kind: str  # "link" | "email" | "phone" | "wifi" | "text"
    url: Optional[str] = None  # adres do przycisku „Otwórz” (tylko http(s), mailto, tel)
    value: Optional[str] = None  # adres e-mail albo numer telefonu
    wifi: Optional[WiFi] = None

    LABELS = {"link": "Link", "email": "E-mail", "phone": "Telefon", "wifi": "Wi-Fi", "text": "Tekst"}

    @property
    def label(self) -> str:
        """Krótka nazwa rodzaju, np. do etykiety nad wynikiem."""
        return self.LABELS[self.kind]

    @property
    def openable_url(self) -> Optional[str]:
        """Adres, który można bezpiecznie otworzyć. Inne schematy (np. file:) nigdy nie są otwierane."""
        return self.url if self.kind in ("link", "email", "phone") else None


TEXT = Payload("text")


def classify(raw: str) -> Payload:
    text = raw.strip()
    lower = text.lower()

    if lower.startswith(("http://", "https://")):
        if any(c.isspace() for c in text):
            return TEXT
        try:
            host = urlsplit(text).hostname
        except ValueError:
            return TEXT
        return Payload("link", url=text) if host else TEXT

    if lower.startswith("mailto:"):
        address = unquote(text[len("mailto:"):].split("?", 1)[0])
        return Payload("email", url=text, value=address) if "@" in address else TEXT

    if lower.startswith("tel:"):
        number = text[len("tel:"):]
        if any(c.isdigit() for c in number):
            return Payload("phone", url=text, value=unquote(number))
        return TEXT

    if lower.startswith("wifi:"):
        wifi = _parse_wifi(text[len("wifi:"):])
        if wifi:
            return Payload("wifi", wifi=wifi)

    return TEXT


def _parse_wifi(body: str) -> Optional[WiFi]:
    """Pola `klucz:wartość` rozdzielone średnikami; `\\` zabezpiecza znaki `\\ ; , : "`."""
    fields: dict[str, str] = {}
    key: Optional[str] = None
    current = ""
    escaping = False

    def finish() -> None:
        nonlocal key, current
        if key is not None:
            fields[key.upper()] = current
        key, current = None, ""

    for ch in body:
        if escaping:
            current += ch
            escaping = False
        elif ch == "\\":
            escaping = True
        elif ch == ";":
            finish()
        elif ch == ":" and key is None:
            key, current = current, ""
        else:
            current += ch
    finish()

    ssid = fields.get("S")
    if not ssid:
        return None
    return WiFi(ssid=ssid,
                password=fields.get("P") or None,
                security=fields.get("T") or None,
                hidden=fields.get("H", "").lower() == "true")
