#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# glyph-arch · deploy the desktop configuration
# ─────────────────────────────────────────────────────────────
# Safely links configs/{hypr,waybar,rofi,mako,eww} into ~/.config,
# links the generated wallpaper, and reloads running services.
#
# Existing real directories are moved to
#   ~/.config/glyph-arch-backup/<timestamp>/
# instead of being deleted.
# ─────────────────────────────────────────────────────────────
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    printf 'error: run this script as your normal user, not root (it writes to $HOME/.config).\n' >&2
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_ROOT="$CONFIG_HOME/glyph-arch-backup/$(date +%Y%m%d-%H%M%S)"
WALLPAPER="$REPO_ROOT/assets/wallpapers/lucent-fluted-dark.png"

say() { printf '\n==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

mkdir -p "$CONFIG_HOME"

# Move a real file/directory aside once per run.
backup_target() {
    local target="$1"
    mkdir -p "$BACKUP_ROOT"
    mv "$target" "$BACKUP_ROOT/$(basename -- "$target")"
    printf '    backed up %s -> %s\n' "$target" "$BACKUP_ROOT"
}

link_config() {
    local name="$1"
    local source="$REPO_ROOT/configs/$name"
    local target="$CONFIG_HOME/$name"

    if [ ! -d "$source" ]; then
        warn "missing source directory: $source"
        return 0
    fi

    if [ -L "$target" ]; then
        if [ "$(readlink -f -- "$target")" = "$(readlink -f -- "$source")" ]; then
            printf '    already linked: %s\n' "$target"
            return 0
        fi
        backup_target "$target"
    elif [ -e "$target" ]; then
        backup_target "$target"
    fi

    ln -s -- "$source" "$target"
    printf '    linked %s -> %s\n' "$target" "$source"
}

say "Linking desktop configuration"
for name in hypr waybar rofi mako eww; do
    link_config "$name"
done

# The wallpaper lives in the repo; expose it at a stable runtime path used
# by Hyprland's swaybg autostart.
mkdir -p "$CONFIG_HOME/glyph-arch"
wallpaper_link="$CONFIG_HOME/glyph-arch/wallpapers"
wallpaper_source="$REPO_ROOT/assets/wallpapers"
if [ -L "$wallpaper_link" ]; then
    if [ "$(readlink -f -- "$wallpaper_link")" != "$(readlink -f -- "$wallpaper_source")" ]; then
        backup_target "$wallpaper_link"
        ln -s -- "$wallpaper_source" "$wallpaper_link"
    fi
elif [ -e "$wallpaper_link" ]; then
    backup_target "$wallpaper_link"
    ln -s -- "$wallpaper_source" "$wallpaper_link"
else
    ln -s -- "$wallpaper_source" "$wallpaper_link"
fi
printf '    linked %s -> %s\n' "$wallpaper_link" "$wallpaper_source"

say "Generating Lucent fluted-glass wallpaper"
if [ -f "$WALLPAPER" ]; then
    printf '    wallpaper present: %s\n' "$WALLPAPER"
elif command -v python3 >/dev/null 2>&1; then
    if python3 "$SCRIPT_DIR/generate-wallpaper.py"; then
        printf '    generated %s\n' "$WALLPAPER"
    else
        warn "could not generate wallpaper (Pillow missing?)"
    fi
else
    warn "python3 not found; install python-pillow or copy a wallpaper manually"
fi

say "Setting executable bits"
chmod +x \
    "$SCRIPT_DIR/install-deps.sh" \
    "$SCRIPT_DIR/setup-links.sh" \
    "$SCRIPT_DIR/generate-wallpaper.py" \
    "$REPO_ROOT/configs/hypr/hyprbars-actions.sh" \
    "$REPO_ROOT/configs/eww/scripts/"*.sh 2>/dev/null || true

say "Reloading running services (best effort)"
if command -v hyprctl >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl reload >/dev/null 2>&1 || warn "hyprctl reload failed"
fi

# hyprbars is a hyprpm plugin: register and enable it from inside a running
# session.  The first run builds the official plugin repository.
if command -v hyprpm >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    if ! hyprpm list 2>/dev/null | grep -q 'hyprland-plugins'; then
        printf '    adding the official plugin repository (first run builds it)\n'
        hyprpm add https://github.com/hyprwm/hyprland-plugins \
            || warn "could not add the hyprland-plugins repository"
    fi
    hyprpm enable hyprbars >/dev/null 2>&1 || warn "could not enable hyprbars"
    hyprpm reload -n >/dev/null 2>&1 || warn "hyprpm reload failed"
fi
if pgrep -x waybar >/dev/null 2>&1; then
    pkill -SIGUSR2 -x waybar 2>/dev/null || true
fi
if pgrep -x mako >/dev/null 2>&1 && command -v makoctl >/dev/null 2>&1; then
    makoctl reload >/dev/null 2>&1 || true
fi
if command -v eww >/dev/null 2>&1; then
    if eww ping >/dev/null 2>&1; then
        eww reload >/dev/null 2>&1 || true
    else
        eww open-many hero battery ram media calendar >/dev/null 2>&1 || true
    fi
fi

say "Done"
printf 'Log out and back in, or run:\n'
printf '  hyprctl reload && hyprpm reload -n\n'
printf '  waybar >/dev/null 2>&1 &\n'
printf '  eww open-many hero battery ram media calendar\n'
