#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# glyph-arch · dependency and font installer
# Target: Arch Linux
# ─────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
FONT_SRC="$REPO_ROOT/assets/fonts"
FONT_DEST="$HOME/.local/share/fonts"

PACKAGES=(
    waybar
    mako
    swaybg
    rofi-wayland
    papirus-icon-theme
    jq
)

if ! command -v pacman >/dev/null 2>&1; then
    printf 'error: pacman not found — this installer targets Arch Linux.\n' >&2
    exit 1
fi

if [ "$(id -u)" -eq 0 ]; then
    PACMAN=(pacman)
else
    PACMAN=(sudo pacman)
fi

printf '\n==> Installing packages\n'
"${PACMAN[@]}" --noconfirm --needed -S "${PACKAGES[@]}"

printf '\n==> Installing bundled fonts\n'
mkdir -p "$FONT_DEST"

installed=0
while IFS= read -r -d '' font; do
    install -m 0644 "$font" "$FONT_DEST/"
    printf '    %s\n' "$(basename -- "$font")"
    installed=$((installed + 1))
done < <(
    find "$FONT_SRC" -type f \
        \( -iname '*.ttf' -o -iname '*.otf' \) -print0 2>/dev/null
)

if [ "$installed" -eq 0 ]; then
    printf '    warning: no .ttf/.otf files found in %s\n' "$FONT_SRC" >&2
else
    printf '    %d font file(s) copied to %s\n' "$installed" "$FONT_DEST"
fi

printf '\n==> Refreshing font cache\n'
fc-cache -fv

printf '\nDone. Log out and back in so Waybar picks up the new fonts.\n'
printf 'Note: NType82 and Lettera Mono LL are proprietary Nothing faces;\n'
printf 'install them manually if you own them. The OFL fallbacks work today.\n'
