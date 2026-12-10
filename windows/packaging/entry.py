"""Punkt startowy wersji .exe (PyInstaller)."""
import os
import sys

if os.environ.get("SMOKE_TEST"):  # CI: czy spakowany program ma wszystkie moduły i działa odczyt kodów
    import tkinter

    import customtkinter  # noqa: F401  (wczytuje motywy z plików danych)
    import certifi
    import pystray  # noqa: F401
    import win32clipboard  # noqa: F401

    from fastqr import __version__, qr, updates  # noqa: F401
    from fastqr.fonts import FONT_DIR
    from fastqr.scanner import detect

    if not os.path.exists(certifi.where()):
        sys.exit("Brak certyfikatów certifi (sprawdzanie aktualizacji)")
    text = "https://github.com/SmileyyPK/FastQR"
    if detect(qr.image(qr.matrix(text, "M"), 8)) != [text]:
        sys.exit("Odczyt kodu QR nie działa")
    print("FastQR", __version__, "· Tcl/Tk", tkinter.Tcl().eval("info patchlevel"))
    fonts = sorted(f.name for f in FONT_DIR.glob("*.ttf"))
    if not fonts:
        sys.exit(f"Brak czcionek w {FONT_DIR}")
    sys.exit(0)

from fastqr.app import run

run()
