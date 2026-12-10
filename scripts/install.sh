#!/bin/bash
# Buduje FastQR w wersji Release i kopiuje aplikację do folderu Aplikacje.
# Użycie: ./scripts/install.sh
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodebuild >/dev/null 2>&1; then
    echo "Nie znaleziono xcodebuild. Zainstaluj Xcode z App Store i uruchom go raz." >&2
    exit 1
fi

# Budujemy poza folderem projektu: iCloud Drive (Biurko/Dokumenty) psuje podpis aplikacji.
BUILD_DIR="${TMPDIR:-/tmp}/FastQRBuild"

echo "==> Buduję FastQR (Release)…"
xcodebuild -project FastQR.xcodeproj -scheme FastQR -configuration Release \
    -destination 'generic/platform=macOS' \
    -derivedDataPath "$BUILD_DIR" build -quiet

APP="$BUILD_DIR/Build/Products/Release/FastQR.app"
if [ ! -d "$APP" ]; then
    echo "Nie znaleziono zbudowanej aplikacji: $APP" >&2
    exit 1
fi

# /Applications, a gdy brak uprawnień: ~/Applications.
TARGET="/Applications"
if [ ! -w "$TARGET" ]; then
    TARGET="$HOME/Applications"
    mkdir -p "$TARGET"
fi

echo "==> Zamykam działającą wersję (jeśli jest)…"
pkill -x FastQR 2>/dev/null || true

echo "==> Kopiuję do ${TARGET}…"
rm -rf "$TARGET/FastQR.app"
ditto "$APP" "$TARGET/FastQR.app"

echo "==> Uruchamiam…"
open "$TARGET/FastQR.app"

echo "Gotowe! Ikona kodu QR jest w pasku menu: ⌃⌥Q tworzy kod ze schowka, ⌃⌥S skanuje ekran."
