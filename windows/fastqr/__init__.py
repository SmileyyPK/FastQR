"""FastQR na Windows: tekst lub link ze schowka zamienia się w kod QR, a drugi skrót skanuje kod z ekranu."""

try:  # plik dopisuje packaging/build.py na podstawie tagu wersji (np. v1.1.0)
    from ._build_version import VERSION as __version__
except ImportError:
    __version__ = "1.2.0"

REPO = "FastQR"  # github.com/SmileyyPK/<REPO>: stąd sprawdzanie aktualizacji
APP_NAME = "FastQR"  # nazwa plików w Releases
