#!/usr/bin/env bash
set -euo pipefail

# Resolve paths from this script so it works regardless of the caller's cwd.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

LAUNCHER_APPID="org.prismlauncher.PrismLauncher"
DAZZLE_ICON="dazzle-desktop.svg"
TARGET="${1:-all}"

require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "ERROR: required command '$1' was not found in PATH." >&2
        exit 1
    fi
}

svg2png() {
    local input_file="$1"
    local output_file="$2"
    local width="$3"
    local height="$4"
    inkscape -w "$width" -h "$height" -o "$output_file" "$input_file"
}

test -s "$DAZZLE_ICON"
# Keep the inherited runtime resource path while replacing its artwork.
cp -v "$DAZZLE_ICON" "../launcher/resources/multimc/scalable/launcher.svg"

case "$TARGET" in
    linux)
        require_command inkscape
        # Linux package expects the legacy AppID-based filename.
        svg2png "$DAZZLE_ICON" "${LAUNCHER_APPID}_256.png" 256 256
        ;;

    windows)
        require_command inkscape
        require_command python
        python -c 'from PIL import Image' >/dev/null 2>&1 || {
            echo "ERROR: Python Pillow is required to create the Windows ICO." >&2
            exit 1
        }
        d="$(mktemp -d)"
        trap 'rm -rf "$d"' EXIT
        svg2png "$DAZZLE_ICON" "$d/dazzle-256.png" 256 256
        python - "$d/dazzle-256.png" "$SCRIPT_DIR/prismlauncher.ico" <<'PY'
import sys
from PIL import Image

source, destination = sys.argv[1:3]
with Image.open(source) as image:
    image.convert("RGBA").save(
        destination,
        format="ICO",
        sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)],
    )
PY
        test -s prismlauncher.ico
        ;;

    macos)
        require_command inkscape
        require_command iconutil
        require_command oxipng
        d="$(mktemp -d)"
        trap 'rm -rf "$d"' EXIT
        iconset="$d/prismlauncher.iconset"
        mkdir -p "$iconset"

        svg2png "$DAZZLE_ICON" "$iconset/icon_16x16.png" 16 16
        svg2png "$DAZZLE_ICON" "$iconset/icon_16x16@2x.png" 32 32
        svg2png "$DAZZLE_ICON" "$iconset/icon_32x32.png" 32 32
        svg2png "$DAZZLE_ICON" "$iconset/icon_32x32@2x.png" 64 64
        svg2png "$DAZZLE_ICON" "$iconset/icon_128x128.png" 128 128
        svg2png "$DAZZLE_ICON" "$iconset/icon_128x128@2x.png" 256 256
        svg2png "$DAZZLE_ICON" "$iconset/icon_256x256.png" 256 256
        svg2png "$DAZZLE_ICON" "$iconset/icon_256x256@2x.png" 512 512
        svg2png "$DAZZLE_ICON" "$iconset/icon_512x512.png" 512 512
        svg2png "$DAZZLE_ICON" "$iconset/icon_512x512@2x.png" 1024 1024

        oxipng --opt max --strip all --alpha --interlace 0 "$iconset"/icon_*.png
        iconutil -c icns "$iconset" -o prismlauncher.icns
        test -s prismlauncher.icns
        ;;

    all)
        # Backwards-compatible developer mode: create every format supported
        # by the current host, while requiring Inkscape for rasterization.
        require_command inkscape
        svg2png "$DAZZLE_ICON" "${LAUNCHER_APPID}_256.png" 256 256
        if command -v python >/dev/null 2>&1 && python -c 'from PIL import Image' >/dev/null 2>&1; then
            bash "$SCRIPT_DIR/genicons.sh" windows
        elif command -v icotool >/dev/null 2>&1 && command -v oxipng >/dev/null 2>&1; then
            d="$(mktemp -d)"
            trap 'rm -rf "$d"' EXIT
            for size in 16 24 32 48 64 128 256; do
                svg2png "$DAZZLE_ICON" "$d/prismlauncher_${size}.png" "$size" "$size"
            done
            oxipng --opt max --strip all --alpha --interlace 0 "$d"/prismlauncher_*.png
            icotool -o prismlauncher.ico -c "$d"/prismlauncher_*.png
        fi
        if command -v iconutil >/dev/null 2>&1 && command -v oxipng >/dev/null 2>&1; then
            bash "$SCRIPT_DIR/genicons.sh" macos
        fi
        ;;

    *)
        echo "Usage: $0 [linux|windows|macos|all]" >&2
        exit 2
        ;;
esac
