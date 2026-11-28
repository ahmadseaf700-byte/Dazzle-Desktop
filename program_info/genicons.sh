#!/usr/bin/env bash
set -euo pipefail

# Resolve paths from this script so it works regardless of the caller's cwd.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

LAUNCHER_APPID="org.prismlauncher.PrismLauncher"
DAZZLE_ICON="dazzle-desktop.svg"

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

require_command inkscape
test -s "$DAZZLE_ICON"

# Linux packaged icon (the filename intentionally follows the legacy AppID).
svg2png "$DAZZLE_ICON" "${LAUNCHER_APPID}_256.png" 256 256

# Windows ICO. This branch is optional on non-Windows hosts.
if command -v icotool >/dev/null 2>&1 && command -v oxipng >/dev/null 2>&1; then
    d="$(mktemp -d)"
    trap 'rm -rf "$d"' EXIT

    for size in 16 24 32 48 64 128 256; do
        svg2png "$DAZZLE_ICON" "$d/prismlauncher_${size}.png" "$size" "$size"
    done

    oxipng --opt max --strip all --alpha --interlace 0 "$d"/prismlauncher_*.png
    icotool -o prismlauncher.ico -c \
        "$d/prismlauncher_256.png" \
        "$d/prismlauncher_128.png" \
        "$d/prismlauncher_64.png" \
        "$d/prismlauncher_48.png" \
        "$d/prismlauncher_32.png" \
        "$d/prismlauncher_24.png" \
        "$d/prismlauncher_16.png"
fi

# macOS ICNS. iconutil writes to the explicit -o path.
if command -v iconutil >/dev/null 2>&1 && command -v oxipng >/dev/null 2>&1; then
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
fi

# Keep the inherited resource path while replacing its artwork with Dazzle's mark.
cp -v "$DAZZLE_ICON" "../launcher/resources/multimc/scalable/launcher.svg"
