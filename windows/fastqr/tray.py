"""Ikona w zasobniku systemowym (obok zegara) – odpowiednik ikony w pasku menu na Macu.

pystray ma własną pętlę komunikatów, więc działa w osobnym wątku. Kliknięcia przekazujemy
do okien przez call_soon – tkinter nie lubi innych wątków.
"""

from __future__ import annotations

import threading
from typing import TYPE_CHECKING

from PIL import Image

from . import __version__
from .theme import APP_ICON

if TYPE_CHECKING:
    from .app import FastQRApp


class Tray:
    def __init__(self, app: "FastQRApp") -> None:
        self.app = app
        self._icon = None

    def _label(self, title: str, action: str) -> str:
        shortcut = self.app.settings.shortcuts.get(action)
        return f"{title}\t{shortcut.label}" if shortcut else title

    def start(self) -> None:
        import pystray

        app, soon = self.app, self.app.call_soon
        menu = pystray.Menu(
            pystray.MenuItem(f"FastQR v{__version__}", None, enabled=False),
            pystray.Menu.SEPARATOR,
            pystray.MenuItem(lambda _i: self._label("Kod QR ze schowka", "generate"),
                             lambda: soon(app.generate_from_clipboard), default=True),
            pystray.MenuItem("Kod QR z wpisanego tekstu…", lambda: soon(app.generate_from_typing)),
            pystray.MenuItem(lambda _i: self._label("Skanuj ekran", "scan"), lambda: soon(app.scan_screen)),
            pystray.Menu.SEPARATOR,
            pystray.MenuItem("Ustawienia…", lambda: soon(app.show_settings)),
            pystray.MenuItem(lambda _i: app.update_menu_title(), lambda: soon(app.update_clicked)),
            pystray.Menu.SEPARATOR,
            pystray.MenuItem("Zakończ", lambda: soon(app.quit)),
        )
        image = Image.open(APP_ICON).convert("RGBA").resize((64, 64), Image.LANCZOS)
        self._icon = pystray.Icon("FastQR", image, "FastQR", menu)
        threading.Thread(target=self._icon.run, name="tray", daemon=True).start()

    def refresh(self) -> None:
        if self._icon is not None:
            self._icon.update_menu()

    def stop(self) -> None:
        if self._icon is not None:
            self._icon.stop()
            self._icon = None
