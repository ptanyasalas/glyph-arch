#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# glyph-arch · dependency, font and plugin installer
# Target: Arch Linux (Hyprland session)
# ─────────────────────────────────────────────────────────────
#
# Installs the complete Lucent desktop:
#   Hyprland · Waybar · Eww · Rofi · Mako · Foot · Thunar
#   PipeWire tools · NetworkManager/BlueZ applets · fonts
#
# Eww and ttf-geist live in the AUR.  yay/paru are used when
# present; otherwise the script builds them with makepkg.  AUR
# failures are warnings: the repository config still deploys.
# ─────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
FONT_SRC="$REPO_ROOT/assets/fonts"
FONT_DEST="$HOME/.local/share/fonts"
WALLPAPER="$REPO_ROOT/assets/wallpapers/lucent-fluted-dark.png"

say() { printf '\n==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

if ! command -v pacman >/dev/null 2>&1; then
    printf 'error: pacman not found — this installer targets Arch Linux.\n' >&2
    exit 1
fi

if [ "$(id -u)" -eq 0 ]; then
    PACMAN=(pacman)
else
    PACMAN=(sudo pacman)
fi

# ── Official repositories ────────────────────────────────────
PACKAGES=(
    # Compositor and session plumbing
    hyprland
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    hyprpolkitagent
    xdg-utils
    wl-clipboard

    # Desktop shell
    waybar
    mako
    swaybg
    rofi
    foot
    thunar
    gvfs
    firefox
    pavucontrol
    blueman
    network-manager-applet
    libdbusmenu-gtk3

    # Sound, media, hardware keys
    playerctl
    pamixer
    brightnessctl

    # Network / Bluetooth backends used by waybar and eww
    networkmanager
    bluez
    bluez-utils

    # Qt / GTK integration
    qt5-wayland
    qt6-wayland
    adwaita-icon-theme
    papirus-icon-theme

    # Fonts, tooling, wallpaper generator, plugin/AUR builds
    noto-fonts
    noto-fonts-emoji
    jq
    python-pillow
    base-devel
    git
    cmake
    meson
    ninja
)

AUR_PACKAGES=(
    eww
    ttf-geist
)

say "Installing official packages"
"${PACMAN[@]}" --noconfirm --needed -S "${PACKAGES[@]}"

# ── AUR fallback ─────────────────────────────────────────────
install_aur() {
    local requested=("$@")
    local missing=()
    local pkg

    for pkg in "${requested[@]}"; do
        if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    if [ "${#missing[@]}" -eq 0 ]; then
        printf '    AUR packages already installed\n'
        return 0
    fi

    if [ "$(id -u)" -eq 0 ]; then
        warn "cannot build AUR packages as root; install ${missing[*]} as your user"
        return 0
    fi

    if command -v yay >/dev/null 2>&1; then
        yay -S --needed --noconfirm "${missing[@]}" || warn "yay failed for ${missing[*]}"
        return 0
    fi

    if command -v paru >/dev/null 2>&1; then
        paru -S --needed --noconfirm "${missing[@]}" || warn "paru failed for ${missing[*]}"
        return 0
    fi

    if ! command -v git >/dev/null 2>&1 || ! command -v makepkg >/dev/null 2>&1; then
        warn "no AUR helper, git or makepkg; install ${missing[*]} manually"
        return 0
    fi

    local tmp
    tmp="$(mktemp -d)"
    for pkg in "${missing[@]}"; do
        printf '\n  building %s from the AUR\n' "$pkg"
        if ! git clone --depth 1 "https://aur.archlinux.org/$pkg.git" "$tmp/$pkg"; then
            warn "could not clone $pkg"
            continue
        fi
        if ! ( cd "$tmp/$pkg" && makepkg -si --noconfirm ); then
            warn "makepkg failed for $pkg; continuing without it"
        fi
    done
    rm -rf "$tmp"
}

say "Installing AUR packages (Eww, Geist)"
install_aur "${AUR_PACKAGES[@]}"

# ── Bundled fonts ────────────────────────────────────────────
say "Installing bundled fonts"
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
    warn "no .ttf/.otf files found in $FONT_SRC"
else
    printf '    %d font file(s) copied to %s\n' "$installed" "$FONT_DEST"
fi

say "Refreshing font cache"
fc-cache -f >/dev/null 2>&1 || warn "fc-cache failed"
printf '    font cache updated\n'

# ── Wallpaper ────────────────────────────────────────────────
say "Generating Lucent fluted-glass wallpaper"
if [ -f "$WALLPAPER" ]; then
    printf '    present: %s\n' "$WALLPAPER"
elif command -v python3 >/dev/null 2>&1; then
    if python3 "$SCRIPT_DIR/generate-wallpaper.py"; then
        printf '    generated %s\n' "$WALLPAPER"
    else
        warn "wallpaper generation failed (Pillow missing?)"
    fi
else
    warn "python3 not found; install python-pillow and run scripts/generate-wallpaper.py"
fi

# ── hyprpm / hyprbars ────────────────────────────────────────
say "Configuring hyprbars"
if command -v hyprpm >/dev/null 2>&1; then
    if [ "$(id -u)" -eq 0 ]; then
        warn "run hyprpm as your normal user, not root"
    elif [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        hyprpm add https://github.com/hyprwm/hyprland-plugins >/dev/null 2>&1 \
            || printf '    plugin repository already present (or add failed)\n'
        if hyprpm enable hyprbars; then
            hyprpm reload -n || warn "hyprpm reload failed; reload manually"
        else
            warn "could not enable hyprbars; run 'hyprpm enable hyprbars' after login"
        fi
    else
        printf '    Hyprland is not running.  After logging in, run:\n'
        printf '      hyprpm add https://github.com/hyprwm/hyprland-plugins\n'
        printf '      hyprpm enable hyprbars\n'
        printf '      hyprpm reload -n\n'
    fi
else
    warn "hyprpm not found; hyprbars titlebars will be unavailable"
fi

# ── Services ─────────────────────────────────────────────────
say "Enabling NetworkManager and Bluetooth"
if command -v systemctl >/dev/null 2>&1; then
    if [ "$(id -u)" -eq 0 ]; then
        systemctl enable --now NetworkManager.service bluetooth.service >/dev/null 2>&1 \
            || warn "could not enable NetworkManager/bluetooth services"
    else
        sudo systemctl enable --now NetworkManager.service bluetooth.service >/dev/null 2>&1 \
            || warn "could not enable NetworkManager/bluetooth services"
    fi
    printf '    services enabled (best effort)\n'
else
    warn "systemctl not found; enable NetworkManager and bluetooth manually"
fi

# ── Deploy configs ───────────────────────────────────────────
if [ "${GLYPH_ARCH_SKIP_LINK:-0}" != "1" ]; then
    if [ "$(id -u)" -eq 0 ]; then
        warn "refusing to deploy configs into /root; run 'bash scripts/setup-links.sh' as your user"
    else
        say "Deploying configuration"
        bash "$SCRIPT_DIR/setup-links.sh"
    fi
fi

say "Done"
printf 'Log out and back in to start Hyprland, then use Super + Space to launch apps,\n'
printf 'Super + I for the control centre, and Super + Return for a terminal.\n'
printf '\nNote: NType82 and Lettera Mono LL are proprietary Nothing faces;\n'
printf 'install them manually if you own them. The OFL fallbacks work today.\n'
