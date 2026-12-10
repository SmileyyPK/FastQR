"""Zrzut ekranu (tylko w pamięci, nigdzie nie zapisywany) i szukanie na nim kodów QR (zxing-cpp)."""

from __future__ import annotations

from typing import Iterable, Optional

import zxingcpp
from PIL import Image


def detect(image: Image.Image) -> list[str]:
    """Teksty wszystkich kodów QR na obrazku, bez powtórek, w kolejności znalezienia."""
    results = zxingcpp.read_barcodes(image.convert("RGB"), formats=zxingcpp.BarcodeFormat.QRCode)
    return _unique(r.text for r in results if r.valid and r.text)


def scan(cursor: Optional[tuple[int, int]] = None) -> list[str]:
    """Zrzut każdego monitora (najpierw tego z kursorem) i teksty znalezionych kodów."""
    import mss  # dopiero tutaj: testy logiki nie potrzebują dostępu do ekranu

    codes: list[str] = []
    with mss.mss() as screen:
        monitors = screen.monitors[1:]  # [0] to wszystkie monitory razem
        if cursor:
            x, y = cursor
            monitors.sort(key=lambda m: not (m["left"] <= x < m["left"] + m["width"]
                                             and m["top"] <= y < m["top"] + m["height"]))
        for monitor in monitors:
            shot = screen.grab(monitor)
            image = Image.frombytes("RGB", shot.size, shot.bgra, "raw", "BGRX")
            codes.extend(detect(image))
    return _unique(codes)


def _unique(texts: Iterable[str]) -> list[str]:
    seen: set[str] = set()
    out = []
    for text in texts:
        if text not in seen:
            seen.add(text)
            out.append(text)
    return out
