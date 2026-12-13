# glyph-arch

A Nothing OS 5.0 “Lucent” desktop for Arch Linux + Hyprland: frosted fluted-glass wallpaper, a floating three-pill dock, Eww desktop widgets and control centre, a centred Rofi launcher, and Lucent notifications.

The four-slot type system is preserved:

| Slot | Stack |
| --- | --- |
| UI | `Geist` |
| Editorial | `NType82 Regular`, `NType82 Headline`, `Source Serif 4` |
| Numeric display | `NType82 Mono`, `Source Serif 4` |
| Technical / Nerd Font | `Lettera Mono LL`, `CommitMono Nerd Font` |

Bundled OFL fonts live in `assets/fonts/`. NType82 and Lettera Mono LL are proprietary Nothing faces and are only used when installed manually.

## Install

```bash
git clone https://github.com/ptanyasalas/glyph-arch.git
cd glyph-arch
bash scripts/install-deps.sh
```

The installer:

- installs Hyprland, Waybar, Eww (AUR fallback), Rofi, Mako, Foot, Thunar, the NetworkManager/BlueZ applets, audio tools and Noto fonts;
- copies the bundled Geist / Source Serif 4 / CommitMono fonts to `~/.local/share/fonts`;
- generates `assets/wallpapers/lucent-fluted-dark.png` when missing (Pillow);
- registers the official Hyprland plugin repository and enables `hyprbars` when Hyprland is running;
- links the configuration into `~/.config` through `scripts/setup-links.sh`.

Existing config directories are moved to `~/.config/glyph-arch-backup/<timestamp>/`, never deleted.

To deploy only the configuration:

```bash
bash scripts/setup-links.sh
```

Set `GLYPH_ARCH_SKIP_LINK=1` to install packages without linking.

After installation, log out and choose **Hyprland** in your display manager.

## Keybinds

| Bind | Action |
| --- | --- |
| `Super + Space` | Rofi application launcher |
| `Super + Return` | Foot terminal |
| `Super + E` | Thunar file manager |
| `Super + I` | Eww control centre |
| `Super + Q` | Close focused window |
| `Super + F` | Toggle fullscreen |
| `Super + V` | Toggle floating |
| `Super + 1…5` | Focus workspace |
| `Super + Shift + 1…5` | Move window to workspace |
| `Super + Shift + M` | Toggle minimized special workspace |
| `Super + S` | Toggle scratchpad |
| `Super + B` | Firefox |
| `Super + M` | Shutdown menu |

## Layout

- **Dock** — three floating Lucent pills, 38 px high: workspaces and app shortcuts; search and pinned apps; tray, network, audio, battery, clock and quick settings.
- **Desktop widgets** — hero clock, battery and memory dot-matrix cards, MPRIS media controls and a calendar on the background layer.
- **Control centre** — volume and brightness sliders, Wi-Fi/Bluetooth/DND toggles, and launchers for `nmtui`, `blueman-manager` and `pavucontrol`.
- **Notifications** — Mako pills on `#141414E6` with Nothing Red `#D71921` reserved for critical urgency and the DND mode hidden.
- **Titlebars** — `hyprbars` with circular close/maximize/minimize buttons; minimize parks the window on `special:minimized`.

## Repository layout

```text
assets/fonts/             bundled OFL fonts
assets/wallpapers/        generated Lucent fluted-glass wallpaper
configs/hypr/             Hyprland Lua config and hyprbars button actions
configs/waybar/           dock config, GTK3 stylesheet, four-slot font notes
configs/eww/              desktop widgets, control centre and telemetry scripts
configs/rofi/             centred Lucent launcher theme
configs/mako/             Lucent notification rules
scripts/install-deps.sh   package, font, wallpaper and plugin installer
scripts/setup-links.sh    safe symlink deployment
scripts/generate-wallpaper.py
```

## Notes

- Waybar runs on GTK3. `configs/waybar/fonts.css` documents the four slots but is deliberately not imported: GTK3 rejects custom properties, so `style.css` uses literal font stacks.
- The wallpaper generator uses Pillow only:

  ```bash
  python3 scripts/generate-wallpaper.py --force --width 3840 --height 2160
  ```

- If the AUR helper or `makepkg` is unavailable, install `eww` and `ttf-geist` manually; the rest of the desktop still deploys.
- Run the installer as your normal user, not as root, so AUR packages can build.
- Volume controls use `pamixer`, so a working PipeWire (with `pipewire-pulse`) or PulseAudio setup is assumed. The installer does not replace an existing audio stack.
- `hyprbars` is built through `hyprpm`; run `bash scripts/setup-links.sh` once from inside Hyprland if the installer ran before your first login.
