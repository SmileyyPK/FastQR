"""Ikona w zasobniku systemowym (obok zegara) – odpowiednik ikony w pasku menu na Macu.

pystray ma własną pętlę komunikatów, więc działa w osobnym wątku. Kliknięcia przekazujemy
do okien przez call_soon – tkinter nie lubi innych wątków.
"""

from __future__ import annotations

import threading
from typing import TYPE_CHECKING

from PIL import Image

from . import __version__
from .i18n import t
from .theme import APP_ICON

if TYPE_CHECKING:
    from .app import FastQRApp


class Tray:
    def __init__(self, app: "FastQRApp") -> None:
        self.app = app
        self._icon = None

    def _label(self, action: str) -> str:
        title = t(f"action.{action}")
        shortcut = self.app.settings.shortcuts.get(action)
        return f"{title}\t{shortcut.label}" if shortcut else title

    def start(self) -> None:
        import pystray

        app, soon = self.app, self.app.call_soon
        menu = pystray.Menu(
            pystray.MenuItem(t("menu.version", version=__version__), None, enabled=False),
            pystray.Menu.SEPARATOR,
            # Napisy jako funkcje: menu czyta je przy każdym odświeżeniu, więc zmiana języka działa od razu.
            pystray.MenuItem(lambda _i: self._label("generate"),
                             lambda: soon(app.generate_from_clipboard), default=True),
            pystray.MenuItem(lambda _i: t("menu.from_typing"), lambda: soon(app.generate_from_typing)),
            pystray.MenuItem(lambda _i: self._label("scan"), lambda: soon(app.scan_screen)),
            pystray.Menu.SEPARATOR,
            pystray.MenuItem(lambda _i: t("menu.settings"), lambda: soon(app.show_settings)),
            pystray.MenuItem(lambda _i: app.update_menu_title(), lambda: soon(app.update_clicked)),
            pystray.Menu.SEPARATOR,
            pystray.MenuItem(lambda _i: t("menu.quit"), lambda: soon(app.quit)),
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
