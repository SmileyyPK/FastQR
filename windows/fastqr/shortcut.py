"""Skrót klawiszowy w formacie WinAPI RegisterHotKey: modyfikatory MOD_* i kod klawisza VK_*."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Optional, Union

from .i18n import t

MOD_ALT, MOD_CONTROL, MOD_SHIFT, MOD_WIN = 0x0001, 0x0002, 0x0004, 0x0008

# Klawisze, które same są modyfikatorami (Shift, Ctrl, Alt, Win, Caps Lock).
MODIFIER_VKS = {0x10, 0x11, 0x12, 0x14, 0x5B, 0x5C, 0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA5}

FUNCTION_KEYS = {0x70 + i: f"F{i + 1}" for i in range(24)}  # F1–F24

SPECIAL_KEYS = {
    0x0D: "Enter", 0x09: "Tab", 0x08: "Backspace", 0x2E: "Delete", 0x2D: "Insert",
    0x25: "←", 0x27: "→", 0x26: "↑", 0x28: "↓", 0x24: "Home", 0x23: "End", 0x21: "PgUp", 0x22: "PgDn",
    0xC0: "`", 0xBD: "-", 0xBB: "=", 0xDB: "[", 0xDD: "]", 0xDC: "\\", 0xBA: ";", 0xDE: "'",
    0xBC: ",", 0xBE: ".", 0xBF: "/",
}

# Na polskiej klawiaturze Ctrl+Alt działa jak AltGr: Ctrl+Alt+S pisze „ś”, Ctrl+Alt+A – „ą” itd.
# Skrót na takiej literze zabrałby użytkownikowi polski znak.
POLISH_ALTGR = {ord(c): p for c, p in zip("ACELNOSXZ", "ąćęłńóśźż")}


@dataclass(frozen=True)
class Shortcut:
    mods: int  # suma MOD_*
    vk: int  # kod klawisza (VK_*)

    @property
    def key(self) -> str:
        return key_name(self.vk)

    @property
    def label(self) -> str:
        """Np. „Ctrl+Alt+Q” – w kolejności jak w Windowsie."""
        parts = []
        if self.mods & MOD_CONTROL:
            parts.append("Ctrl")
        if self.mods & MOD_ALT:
            parts.append("Alt")
        if self.mods & MOD_SHIFT:
            parts.append("Shift")
        if self.mods & MOD_WIN:
            parts.append("Win")
        return "+".join(parts + [self.key])

    def to_json(self) -> dict:
        return {"mods": self.mods, "vk": self.vk}

    @classmethod
    def from_json(cls, data: object) -> Optional["Shortcut"]:
        if not isinstance(data, dict):
            return None
        try:
            return cls(int(data["mods"]), int(data["vk"]))
        except (KeyError, TypeError, ValueError):
            return None


GENERATE_DEFAULT = Shortcut(MOD_CONTROL | MOD_ALT, ord("Q"))
# Nie Ctrl+Alt+S jak na Macu – to „ś” na polskiej klawiaturze. W leży tuż obok Q.
SCAN_DEFAULT = Shortcut(MOD_CONTROL | MOD_ALT, ord("W"))


def key_name(vk: int) -> str:
    if vk == 0x20:
        return t("key.space")
    if vk in FUNCTION_KEYS:
        return FUNCTION_KEYS[vk]
    if vk in SPECIAL_KEYS:
        return SPECIAL_KEYS[vk]
    if 0x30 <= vk <= 0x39 or 0x41 <= vk <= 0x5A:
        return chr(vk)
    if 0x60 <= vk <= 0x69:
        return f"Num {vk - 0x60}"
    return f"#{vk}"


class RecordingProblem:
    """Powód, dla którego naciśnięcie nie może być skrótem. str() daje tekst pod polem w bieżącym języku."""

    def __init__(self, key: str = "", **kwargs: object) -> None:
        self.key = key
        self.kwargs = kwargs

    def __str__(self) -> str:
        return t(self.key, **self.kwargs) if self.key else ""

    def __bool__(self) -> bool:
        return bool(self.key)

    def __contains__(self, text: str) -> bool:
        return text in str(self)


ONLY_MODIFIER = RecordingProblem()
NEEDS_MODIFIERS = RecordingProblem("shortcut.needs_modifiers")


def from_keypress(vk: int, mods: int) -> Union[Shortcut, RecordingProblem]:
    """Skrót z naciśnięcia klawisza w polu nagrywania (albo powód, dlaczego się nie nadaje)."""
    if vk in MODIFIER_VKS:
        return ONLY_MODIFIER
    if vk in FUNCTION_KEYS:
        return Shortcut(mods, vk)
    strong = mods & (MOD_CONTROL | MOD_ALT | MOD_WIN)
    if not strong or bin(mods).count("1") < 2:
        return NEEDS_MODIFIERS
    altgr = mods & MOD_CONTROL and mods & MOD_ALT and not mods & MOD_WIN
    if altgr and vk in POLISH_ALTGR:
        shortcut = Shortcut(mods, vk)
        return RecordingProblem("shortcut.altgr", shortcut=shortcut.label, char=POLISH_ALTGR[vk])
    return Shortcut(mods, vk)
