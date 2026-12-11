"""Ustawienia w pliku JSON: %APPDATA%\\FastQR\\settings.json (poza Windowsem: ~/.fastqr/)."""

from __future__ import annotations

import json
import os
from dataclasses import dataclass, field
from pathlib import Path
from typing import Optional

from . import i18n
from .qr import CORRECTIONS
from .shortcut import GENERATE_DEFAULT, SCAN_DEFAULT, Shortcut

ACTIONS = ("generate", "scan")
DEFAULTS = {"generate": GENERATE_DEFAULT, "scan": SCAN_DEFAULT}


def action_title(action: str) -> str:
    """Name of the action ("generate" / "scan") in the current language."""
    return i18n.t(f"action.{action}")


def default_dir() -> Path:
    appdata = os.environ.get("APPDATA")
    return Path(appdata) / "FastQR" if appdata else Path.home() / ".fastqr"


@dataclass
class Settings:
    path: Path
    correction: str = "M"
    copy_scan_result: bool = True  # jeden znaleziony kod od razu trafia do schowka
    welcome_shown: bool = False
    language: str = i18n.DEFAULT  # "en" (default) or "pl"; no saved choice means English
    # None = skrót wyłączony
    shortcuts: dict[str, Optional[Shortcut]] = field(default_factory=lambda: dict(DEFAULTS))

    @classmethod
    def load(cls, directory: Optional[Path] = None) -> "Settings":
        path = (directory or default_dir()) / "settings.json"
        settings = cls(path)
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return settings
        if not isinstance(data, dict):
            return settings
        if data.get("correction") in CORRECTIONS:
            settings.correction = data["correction"]
        if isinstance(data.get("copy_scan_result"), bool):
            settings.copy_scan_result = data["copy_scan_result"]
        settings.welcome_shown = bool(data.get("welcome_shown", False))
        settings.language = i18n.normalize(data.get("language"))
        stored = data.get("shortcuts")
        if isinstance(stored, dict):
            for action in ACTIONS:
                if action in stored:
                    # „null” znaczy, że użytkownik wyłączył skrót; brak klucza – domyślny.
                    value = stored[action]
                    settings.shortcuts[action] = None if value is None else (
                        Shortcut.from_json(value) or DEFAULTS[action])
        return settings

    def save(self) -> None:
        data = {
            "correction": self.correction,
            "copy_scan_result": self.copy_scan_result,
            "welcome_shown": self.welcome_shown,
            "language": self.language,
            "shortcuts": {a: (s.to_json() if s else None) for a, s in self.shortcuts.items()},
        }
        try:
            self.path.parent.mkdir(parents=True, exist_ok=True)
            tmp = self.path.with_suffix(".tmp")
            tmp.write_text(json.dumps(data, indent=2), encoding="utf-8")
            tmp.replace(self.path)
        except OSError:
            pass  # brak zapisu nie może wyłączyć aplikacji; ustawienia działają do zamknięcia

    def conflict(self, shortcut: Shortcut, action: str) -> Optional[str]:
        """Inna akcja, która ma już ten sam skrót."""
        for other in ACTIONS:
            if other != action and self.shortcuts.get(other) == shortcut:
                return other
        return None
