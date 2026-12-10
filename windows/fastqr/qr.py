"""Tworzenie kodów QR (segno) i rysowanie ich jako ostrego obrazka PNG. Odpowiednik QRGenerator.swift."""

from __future__ import annotations

import io
from dataclasses import dataclass

import segno
from PIL import Image

# Poziom korekcji -> (etykieta w ustawieniach, ile bajtów mieści największy kod: wersja 40, tryb bajtowy)
CORRECTIONS = {
    "L": ("L · 7%", 2953),
    "M": ("M · 15%", 2331),
    "Q": ("Q · 25%", 1663),
    "H": ("H · 30%", 1273),
}

# Margines wokół kodu w modułach. Standard wymaga 4, inaczej część czytników nie znajdzie kodu.
QUIET_ZONE = 4


class QRError(Exception):
    pass


class EmptyText(QRError):
    pass


@dataclass
class TooLong(QRError):
    """Tekst ma `size` bajtów w UTF-8, a przy wybranej korekcji mieści się `limit`."""
    size: int
    limit: int


@dataclass(frozen=True)
class Matrix:
    size: int  # liczba modułów w boku (21 dla najmniejszego kodu, 177 dla największego)
    modules: tuple[tuple[bool, ...], ...]  # True = moduł ciemny, wiersz po wierszu od góry

    def __getitem__(self, xy: tuple[int, int]) -> bool:
        x, y = xy
        return self.modules[y][x]


def matrix(text: str, correction: str = "M") -> Matrix:
    data = text.encode("utf-8")
    if not data:
        raise EmptyText()
    limit = CORRECTIONS[correction][1]
    if len(data) > limit:
        raise TooLong(len(data), limit)
    try:
        code = segno.make_qr(text, error=correction.lower(), boost_error=False, encoding="utf-8")
    except segno.DataOverflowError as error:
        raise TooLong(len(data), limit) from error
    rows = tuple(tuple(bool(m) for m in row) for row in code.matrix)
    return Matrix(len(rows), rows)


def image(m: Matrix, pixels_per_module: int) -> Image.Image:
    """Czarne moduły na białym tle, z marginesem QUIET_ZONE, ostre krawędzie (bez rozmycia)."""
    side_modules = m.size + 2 * QUIET_ZONE
    small = Image.new("1", (side_modules, side_modules), 1)
    pixels = small.load()
    for y in range(m.size):
        for x in range(m.size):
            if m[x, y]:
                pixels[x + QUIET_ZONE, y + QUIET_ZONE] = 0
    scale = max(1, pixels_per_module)
    return small.resize((side_modules * scale, side_modules * scale), Image.NEAREST).convert("L")


def image_for_side(m: Matrix, target_side: int = 1024) -> Image.Image:
    """Obrazek ok. `target_side` pikseli (całkowita liczba pikseli na moduł)."""
    modules = m.size + 2 * QUIET_ZONE
    return image(m, max(4, target_side // modules))


def png_bytes(img: Image.Image) -> bytes:
    buffer = io.BytesIO()
    img.save(buffer, format="PNG")
    return buffer.getvalue()
