"""Wygląd jak na stronie smileyy. i w wersji na Maca: czarne tło, czerwony akcent,
Space Grotesk w interfejsie i JetBrains Mono w drobnych etykietach. Tylko ciemny motyw."""

from __future__ import annotations

import base64
import io
import tkinter
from pathlib import Path
from typing import Callable, Optional

import customtkinter as ctk
from PIL import Image

from .fonts import mono, sans

ASSETS = Path(__file__).resolve().parent / "assets"
APP_ICON = ASSETS / "icon.png"
APP_ICO = ASSETS / "icon.ico"

# ---------- kolory (te same co w Theme.swift i na stronie) ----------
BG = "#070708"
BG_2 = "#0c0c0e"
PANEL = "#101012"
PANEL_2 = "#151518"
LINE = "#1c1c1f"
LINE_2 = "#2e2e31"
TEXT = "#f5f5f6"
MUTED = "#a1a1aa"
DIM = "#63636c"
RED = "#ff2a3d"
RED_HOVER = "#ff4757"
RED_SOFT = "#26090c"
RED_LINE = "#7a1520"
ERROR_TEXT = "#fca5ad"
ON_RED = "#0a0a0a"
ICON_TILE = "#1a1a1d"


def font(size: float, bold: bool = False) -> ctk.CTkFont:
    return ctk.CTkFont(family=sans(), size=round(size), weight="bold" if bold else "normal")


def mono_font(size: float, bold: bool = False) -> ctk.CTkFont:
    return ctk.CTkFont(family=mono(), size=round(size), weight="bold" if bold else "normal")


class Picture(ctk.CTkImage):
    """CTkImage, który oddaje obraz do Tk jako PNG, a nie przez ImageTk z Pillow.

    W części kompilacji Pythona Tk jest wbudowane tak, że ImageTk nie może się do niego podłączyć.
    Tk 8.6 sam czyta PNG, więc ta droga działa wszędzie (to samo rozwiązanie co w Schowku).
    `render(width, height)` pozwala narysować obraz od razu w docelowym rozmiarze –
    kod QR musi mieć ostre krawędzie, więc nie może być skalowany z rozmyciem.
    """

    def __init__(self, image: Optional[Image.Image], size: tuple[int, int],
                 render: Optional[Callable[[int, int], Image.Image]] = None) -> None:
        placeholder = image or Image.new("RGBA", size)
        super().__init__(light_image=placeholder, size=size)
        self._picture = placeholder.convert("RGBA")
        self._render = render
        self._wanted = size
        self._photos: dict[tuple[int, int], tkinter.PhotoImage] = {}

    def create_scaled_photo_image(self, widget_scaling: float, appearance_mode: str) -> tkinter.PhotoImage:
        size = (max(1, round(self._wanted[0] * widget_scaling)), max(1, round(self._wanted[1] * widget_scaling)))
        if size not in self._photos:
            picture = self._render(*size) if self._render else self._picture.resize(size, Image.LANCZOS)
            buffer = io.BytesIO()
            picture.save(buffer, format="PNG")
            self._photos[size] = tkinter.PhotoImage(data=base64.b64encode(buffer.getvalue()).decode("ascii"))
        return self._photos[size]


def app_icon(size: int) -> Optional[Picture]:
    try:
        return Picture(Image.open(APP_ICON), (size, size))
    except OSError:
        return None


def primary_button(master, text: str, command, **kwargs) -> ctk.CTkButton:
    return ctk.CTkButton(master, text=text, command=command, height=36, corner_radius=10,
                         fg_color=RED, hover_color=RED_HOVER, text_color=ON_RED,
                         text_color_disabled="#5a1a20", font=font(13, bold=True), **kwargs)


def ghost_button(master, text: str, command, compact: bool = False, **kwargs) -> ctk.CTkButton:
    return ctk.CTkButton(master, text=text, command=command, height=28 if compact else 36,
                         corner_radius=8 if compact else 10, fg_color=PANEL_2, hover_color="#1d1d21",
                         border_width=1, border_color=LINE_2, text_color=TEXT, text_color_disabled=DIM,
                         font=font(12 if compact else 13), **kwargs)


def mono_label(master, text: str, color: str = MUTED, size: int = 11) -> ctk.CTkLabel:
    return ctk.CTkLabel(master, text=text.upper(), text_color=color, font=mono_font(size), height=16)


def set_window_icon(window) -> None:
    """Ikona FastQR w pasku tytułu (zamiast niebieskiej ikony customtkinter)."""
    try:
        if APP_ICO.exists() and window.tk.call("tk", "windowingsystem") == "win32":
            # customtkinter ustawia własną ikonę po 200 ms – nadpisujemy ją później
            window.after(250, lambda: window.iconbitmap(str(APP_ICO)))
    except tkinter.TclError:
        pass
