"""UI texts in English (default) and Polish. Same keys as FastQR/Support/L10n.swift.

t("key", name=value) returns the text in the current language. The language comes from the
settings (Settings.language); without a saved choice it is English — never guessed from the system.
"""

from __future__ import annotations

DEFAULT = "en"
LANGUAGES = {"en": "English", "pl": "Polski"}

STRINGS: dict[str, dict[str, str]] = {
    "en": {
        # tray menu
        "menu.version": "FastQR v{version}",
        "menu.from_typing": "QR code from typed text…",
        "menu.settings": "Settings…",
        "menu.check_updates": "Check for updates…",
        "menu.download_update": "Download new version {version}…",
        "menu.quit": "Quit",
        "action.generate": "QR code from clipboard",
        "action.scan": "Scan screen",
        "already_running": "FastQR is already running. Its icon is in the system tray next to the clock.",
        # generator
        "generator.header": "QR code",
        "generator.no_clipboard_text": "There is no text on the clipboard. Type it below.",
        "generator.too_long": "Text too long: {size} of {limit} bytes. Shorten it or pick a lower "
                              "error correction in Settings.",
        "generator.empty": "Type text or a link and the code appears right away.",
        "generator.status": "{kind} · {count} · correction {level}",
        "generator.chars_one": "1 character",
        "generator.chars_few": "{n} characters",
        "generator.chars_many": "{n} characters",
        "generator.copy_image": "Copy image",
        "generator.save_png": "Save PNG…",
        "generator.copy_failed": "Failed",
        "save.title": "Save QR code",
        "save.file_name": "qr-code.png",
        "save.file_type": "PNG image",
        "save.failed": "Could not save the file:\n{error}",
        "common.copied": "Copied ✓",
        "common.done": "Done",
        "common.close": "Close",
        "common.settings": "Settings",
        # scan
        "scan.header": "Screen scan",
        "scan.found_one": "QR code found",
        "scan.found_few": "{n} QR codes found",
        "scan.found_many": "{n} QR codes found",
        "scan.not_found_title": "No QR code on the screen.",
        "scan.not_found_text": "Make sure the whole code is visible and not covered. If it is very small, "
                               "zoom in (Ctrl +) and try again.",
        "scan.again": "Scan again",
        "scan.copied_to_clipboard": "Copied to clipboard ✓",
        "scan.write_email": "Write e-mail",
        "scan.call": "Call",
        "scan.open_link": "Open link",
        "scan.copy_password": "Copy password",
        "scan.copy_all": "Copy all",
        "scan.copy": "Copy",
        "scan.wifi_network": "Network",
        "scan.wifi_password": "Password",
        "scan.wifi_no_password": "none (open network)",
        "scan.wifi_security": "Security",
        "scan.wifi_hidden": "Hidden",
        "scan.wifi_yes": "yes",
        "scan.failed": "Could not take a screenshot.",
        # payload kinds
        "payload.link": "Link",
        "payload.email": "E-mail",
        "payload.phone": "Phone",
        "payload.wifi": "Wi-Fi",
        "payload.text": "Text",
        # welcome
        "welcome.header": "Welcome",
        "welcome.title": "FastQR runs in the system tray",
        "welcome.text": "{generate} turns text or a link on the clipboard into a QR code.\n"
                        "{scan} looks for a QR code on the screen and reads it.\n\n"
                        "The FastQR icon next to the clock (sometimes hidden under the ^ arrow) has the same "
                        "actions and Settings, where you can change the shortcuts.",
        # updates
        "update.header": "Update",
        "update.new_title": "New version {version}",
        "update.new_text": "Download it and replace the current FastQR file. Your settings and shortcuts stay.",
        "update.download": "Download",
        "update.later": "Later",
        "update.latest_title": "You have the latest version",
        "update.latest_text": "FastQR {version} is up to date.",
        "update.failed_title": "Could not check",
        "update.err_offline": "No connection to GitHub. Check your internet.",
        "update.err_no_release": "There are no releases on GitHub yet.",
        "update.err_rate_limited": "GitHub is limiting requests for now. Try again later.",
        "update.err_http": "GitHub responded with error {code}.",
        "update.err_invalid": "GitHub returned a release without a version number.",
        "update.err_other": "Could not check for updates ({name}).",
        # shortcuts
        "key.space": "Space",
        "shortcut.needs_modifiers": "Use at least two modifier keys, e.g. Ctrl+Alt or Ctrl+Shift. "
                                    "F1–F24 keys can be used alone.",
        "shortcut.altgr": "On a Polish keyboard {shortcut} types “{char}”. Pick another letter or add the Win key.",
        "shortcut.taken": "{shortcut} is already used by another program. Pick another shortcut.",
        "shortcut.failed": "Could not set {shortcut} (error {code}).",
        "shortcut.conflict": "{shortcut} is already set for “{action}”.",
        "shortcut.press": "Press a shortcut…",
        "shortcut.none": "none",
        # settings window
        "settings.window_title": "FastQR – Settings",
        "settings.title": "Settings",
        "settings.subtitle": "Shortcuts, code look and screen scanning.",
        "settings.shortcuts": "Shortcuts",
        "settings.shortcuts_note": "Shortcuts work in every program. Click a field and press a new combination.",
        "settings.defaults": "Defaults",
        "settings.creating": "Creating codes",
        "settings.correction": "Error correction",
        "settings.correction_note": "Higher correction lets the code be read even when it is partly covered or "
                                    "dirty, but it holds less text. M is almost always enough.",
        "settings.scanning": "Screen scanning",
        "settings.copy_result": "Copy the read text to the clipboard",
        "settings.scanning_note": "Windows needs no separate permission. The screenshot exists only in memory, "
                                  "just while looking for the code. Nothing is saved or sent. When there are "
                                  "several codes on the screen, you copy the one you want with its button.",
        "settings.system": "System",
        "settings.autostart": "Start with Windows",
        "settings.autostart_exe_only": "Autostart works in the .exe version downloaded from Releases.",
        "settings.autostart_failed": "Could not change autostart: {error}",
        "settings.language": "Language",
        "settings.saved_instantly": "Changes are saved instantly",
        "settings.esc_close": "Esc close",
    },
    "pl": {
        "menu.version": "FastQR v{version}",
        "menu.from_typing": "Kod QR z wpisanego tekstu…",
        "menu.settings": "Ustawienia…",
        "menu.check_updates": "Sprawdź aktualizacje…",
        "menu.download_update": "Pobierz nową wersję {version}…",
        "menu.quit": "Zakończ",
        "action.generate": "Kod QR ze schowka",
        "action.scan": "Skanuj ekran",
        "already_running": "FastQR już działa. Jego ikona jest w zasobniku obok zegara.",
        "generator.header": "Kod QR",
        "generator.no_clipboard_text": "W schowku nie ma tekstu. Wpisz go poniżej.",
        "generator.too_long": "Za długi tekst: {size} z {limit} bajtów. Skróć go albo wybierz "
                              "niższą korekcję w Ustawieniach.",
        "generator.empty": "Wpisz tekst albo link, a kod pojawi się od razu.",
        "generator.status": "{kind} · {count} · korekcja {level}",
        "generator.chars_one": "1 znak",
        "generator.chars_few": "{n} znaki",
        "generator.chars_many": "{n} znaków",
        "generator.copy_image": "Kopiuj obraz",
        "generator.save_png": "Zapisz PNG…",
        "generator.copy_failed": "Nie udało się",
        "save.title": "Zapisz kod QR",
        "save.file_name": "kod-qr.png",
        "save.file_type": "Obraz PNG",
        "save.failed": "Nie udało się zapisać pliku:\n{error}",
        "common.copied": "Skopiowano ✓",
        "common.done": "Gotowe",
        "common.close": "Zamknij",
        "common.settings": "Ustawienia",
        "scan.header": "Skanowanie ekranu",
        "scan.found_one": "Znaleziono kod QR",
        "scan.found_few": "Znaleziono {n} kody QR",
        "scan.found_many": "Znaleziono {n} kodów QR",
        "scan.not_found_title": "Nie widzę kodu QR na ekranie.",
        "scan.not_found_text": "Sprawdź, czy kod jest cały widoczny i niczym nie zasłonięty. Jeśli jest "
                               "bardzo mały, powiększ go (Ctrl +) i spróbuj jeszcze raz.",
        "scan.again": "Skanuj ponownie",
        "scan.copied_to_clipboard": "Skopiowano do schowka ✓",
        "scan.write_email": "Napisz e-mail",
        "scan.call": "Zadzwoń",
        "scan.open_link": "Otwórz link",
        "scan.copy_password": "Kopiuj hasło",
        "scan.copy_all": "Kopiuj całość",
        "scan.copy": "Kopiuj",
        "scan.wifi_network": "Sieć",
        "scan.wifi_password": "Hasło",
        "scan.wifi_no_password": "brak (sieć otwarta)",
        "scan.wifi_security": "Zabezpieczenia",
        "scan.wifi_hidden": "Ukryta",
        "scan.wifi_yes": "tak",
        "scan.failed": "Nie udało się zrobić zrzutu ekranu.",
        "payload.link": "Link",
        "payload.email": "E-mail",
        "payload.phone": "Telefon",
        "payload.wifi": "Wi-Fi",
        "payload.text": "Tekst",
        "welcome.header": "Witaj",
        "welcome.title": "FastQR działa w zasobniku systemowym",
        "welcome.text": "{generate} zamienia tekst lub link ze schowka w kod QR.\n"
                        "{scan} szuka kodu QR na ekranie i go odczytuje.\n\n"
                        "Ikona FastQR obok zegara (czasem schowana pod strzałką ^) ma te same akcje i Ustawienia, "
                        "w których zmienisz skróty.",
        "update.header": "Aktualizacja",
        "update.new_title": "Nowa wersja {version}",
        "update.new_text": "Pobierz ją i zastąp obecny plik FastQR. Ustawienia i skróty zostaną.",
        "update.download": "Pobierz",
        "update.later": "Później",
        "update.latest_title": "Masz najnowszą wersję",
        "update.latest_text": "FastQR {version} jest aktualny.",
        "update.failed_title": "Nie udało się sprawdzić",
        "update.err_offline": "Brak połączenia z GitHubem. Sprawdź internet.",
        "update.err_no_release": "Na GitHubie nie ma jeszcze żadnego wydania.",
        "update.err_rate_limited": "GitHub chwilowo ograniczył liczbę zapytań. Spróbuj później.",
        "update.err_http": "GitHub odpowiedział błędem {code}.",
        "update.err_invalid": "GitHub zwrócił wydanie bez numeru wersji.",
        "update.err_other": "Nie udało się sprawdzić aktualizacji ({name}).",
        "key.space": "Spacja",
        "shortcut.needs_modifiers": "Użyj co najmniej dwóch klawiszy specjalnych, np. Ctrl+Alt albo Ctrl+Shift. "
                                    "Klawisze F1–F24 mogą być same.",
        "shortcut.altgr": "{shortcut} to na polskiej klawiaturze „{char}”. Wybierz inną literę albo dodaj klawisz Win.",
        "shortcut.taken": "{shortcut} jest już zajęty przez inny program. Wybierz inny skrót.",
        "shortcut.failed": "Nie udało się ustawić {shortcut} (błąd {code}).",
        "shortcut.conflict": "{shortcut} jest już ustawiony dla „{action}”.",
        "shortcut.press": "Naciśnij skrót…",
        "shortcut.none": "brak",
        "settings.window_title": "FastQR – Ustawienia",
        "settings.title": "Ustawienia",
        "settings.subtitle": "Skróty, wygląd kodów i skanowanie ekranu.",
        "settings.shortcuts": "Skróty",
        "settings.shortcuts_note": "Skróty działają w każdym programie. Kliknij pole i naciśnij nową kombinację.",
        "settings.defaults": "Domyślne",
        "settings.creating": "Tworzenie kodu",
        "settings.correction": "Korekcja błędów",
        "settings.correction_note": "Wyższa korekcja pozwala odczytać kod nawet wtedy, gdy jest częściowo "
                                    "zasłonięty lub zabrudzony, ale mieści mniej tekstu. M wystarcza prawie zawsze.",
        "settings.scanning": "Skanowanie ekranu",
        "settings.copy_result": "Kopiuj odczytany tekst do schowka",
        "settings.scanning_note": "Windows nie wymaga osobnej zgody. Zrzut ekranu powstaje tylko w pamięci, "
                                  "na chwilę szukania kodu. Nic nie jest zapisywane ani wysyłane. Gdy na ekranie "
                                  "jest kilka kodów, kopiujesz wybrany przyciskiem.",
        "settings.system": "System",
        "settings.autostart": "Uruchamiaj przy starcie Windowsa",
        "settings.autostart_exe_only": "Autostart działa w wersji .exe pobranej z Releases.",
        "settings.autostart_failed": "Nie udało się zmienić autostartu: {error}",
        "settings.language": "Język",
        "settings.saved_instantly": "Zmiany zapisują się od razu",
        "settings.esc_close": "Esc zamknij",
    },
}

_language = DEFAULT


def normalize(language: object) -> str:
    """Known language code or the default (English)."""
    return language if isinstance(language, str) and language in STRINGS else DEFAULT


def set_language(language: object) -> None:
    global _language
    _language = normalize(language)


def get_language() -> str:
    return _language


def t(key: str, **kwargs: object) -> str:
    """Text for `key` in the current language (English when a key is missing), with {placeholders} filled."""
    text = STRINGS[_language].get(key) or STRINGS[DEFAULT][key]
    return text.format(**kwargs) if kwargs else text


def plural(n: int, one: str, few: str, many: str) -> str:
    """Picks the plural key: Polish has one/few/many forms, English only one/other."""
    if n == 1:
        return t(one, n=n)
    if _language == "pl" and 2 <= n % 10 <= 4 and not 12 <= n % 100 <= 14:
        return t(few, n=n)
    return t(many, n=n)
